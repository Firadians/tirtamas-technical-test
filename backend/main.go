package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"
)

type TaskStatus string

const (
	StatusPending TaskStatus = "pending"
	StatusDone    TaskStatus = "done"
	defaultLimit  = 10
	maxLimit      = 50
)

type Task struct {
	ID          string     `json:"id"`
	Title       string     `json:"title"`
	Description string     `json:"description"`
	Status      TaskStatus `json:"status"`
	CreatedAt   time.Time  `json:"created_at"`
	UpdatedAt   time.Time  `json:"updated_at"`
}

type createTaskRequest struct {
	Title       string `json:"title"`
	Description string `json:"description"`
}

type updateTaskRequest struct {
	Status TaskStatus `json:"status"`
}

type errorResponse struct {
	Error string `json:"error"`
}

type paginatedTasksResponse struct {
	Data       []Task `json:"data"`
	Page       int    `json:"page"`
	Limit      int    `json:"limit"`
	Total      int    `json:"total"`
	TotalPages int    `json:"total_pages"`
	HasMore    bool   `json:"has_more"`
}

type taskStore struct {
	mu        sync.RWMutex
	tasks     map[string]Task
	idCounter int
}

func newTaskStore() *taskStore {
	store := &taskStore{tasks: make(map[string]Task)}

	now := time.Now().UTC()
	seedTasks := []struct {
		title       string
		description string
		status      TaskStatus
		ageHours    int
	}{
		{"Setup project structure", "Organize Flutter project with presentation, domain, and data layers.", StatusDone, 72},
		{"Integrate API", "Connect Flutter app to backend endpoints for CRUD operations.", StatusPending, 68},
		{"Implement BLoC state management", "Create TaskListBloc, AddTaskBloc, and TaskDetailBloc for each feature.", StatusDone, 64},
		{"Configure GoRouter navigation", "Set up declarative routes with per-screen BLoC providers.", StatusDone, 60},
		{"Add form validation", "Validate title and description fields on the add task screen.", StatusPending, 56},
		{"Build task detail page", "Display full task info and allow status toggling.", StatusDone, 52},
		{"Handle loading states", "Show loading, empty, and error views across all screens.", StatusDone, 48},
		{"Add local caching", "Cache tasks with SharedPreferences for offline read support.", StatusPending, 44},
		{"Write unit tests", "Cover BLoC logic and model serialization with tests.", StatusPending, 40},
		{"Write widget tests", "Test reusable widgets like TaskStatusChip.", StatusDone, 36},
		{"Setup dependency injection", "Register services and BLoCs with get_it.", StatusDone, 32},
		{"Create Golang backend", "Build REST API with GET, POST, and PATCH endpoints.", StatusDone, 28},
		{"Dockerize backend", "Add Dockerfile and docker-compose for easy local setup.", StatusPending, 24},
		{"Add pull-to-refresh", "Allow users to refresh the task list manually.", StatusDone, 20},
		{"Auto-refresh after update", "Refresh list when returning from task detail after status change.", StatusDone, 16},
		{"Configure API base URL", "Support localhost, Android emulator, and ngrok URLs.", StatusPending, 12},
		{"Improve error handling", "Map network and server errors to user-friendly messages.", StatusDone, 10},
		{"Add release build script", "Run tests and analyze before building APK and AAB.", StatusPending, 8},
		{"Document architecture in README", "Explain layers, BLoC choice, and setup instructions.", StatusDone, 6},
		{"Implement pagination", "Add paginated task list with infinite scroll on frontend and backend.", StatusPending, 4},
		{"Add CI pipeline", "Automate analyze and test on every push with GitHub Actions.", StatusPending, 2},
		{"Prepare demo screenshots", "Capture task list, add task, detail, and status update flows.", StatusPending, 1},
		{"Review code quality", "Ensure naming conventions and separation of concerns are consistent.", StatusPending, 0},
		{"Optimize list performance", "Use pagination and efficient list rendering for large datasets.", StatusPending, 0},
		{"Final submission check", "Verify README, tests, backend, and demo materials are complete.", StatusPending, 0},
	}

	for index, seed := range seedTasks {
		id := fmt.Sprintf("seed-%d", index+1)
		createdAt := now.Add(-time.Duration(seed.ageHours) * time.Hour)
		store.tasks[id] = Task{
			ID:          id,
			Title:       seed.title,
			Description: seed.description,
			Status:      seed.status,
			CreatedAt:   createdAt,
			UpdatedAt:   createdAt,
		}
	}

	store.idCounter = len(seedTasks)
	return store
}

func (s *taskStore) listSorted() []Task {
	s.mu.RLock()
	defer s.mu.RUnlock()

	result := make([]Task, 0, len(s.tasks))
	for _, task := range s.tasks {
		result = append(result, task)
	}

	sort.Slice(result, func(i, j int) bool {
		return result[i].CreatedAt.After(result[j].CreatedAt)
	})

	return result
}

func (s *taskStore) listPaginated(page, limit int) paginatedTasksResponse {
	allTasks := s.listSorted()
	total := len(allTasks)

	if total == 0 {
		return paginatedTasksResponse{
			Data:       []Task{},
			Page:       page,
			Limit:      limit,
			Total:      0,
			TotalPages: 0,
			HasMore:    false,
		}
	}

	start := (page - 1) * limit
	if start >= total {
		return paginatedTasksResponse{
			Data:       []Task{},
			Page:       page,
			Limit:      limit,
			Total:      total,
			TotalPages: (total + limit - 1) / limit,
			HasMore:    false,
		}
	}

	end := start + limit
	if end > total {
		end = total
	}

	totalPages := (total + limit - 1) / limit
	hasMore := page < totalPages

	return paginatedTasksResponse{
		Data:       allTasks[start:end],
		Page:       page,
		Limit:      limit,
		Total:      total,
		TotalPages: totalPages,
		HasMore:    hasMore,
	}
}

func (s *taskStore) get(id string) (Task, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	task, ok := s.tasks[id]
	return task, ok
}

func (s *taskStore) create(title, description string) Task {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UTC()
	task := Task{
		ID:          fmt.Sprintf("task-%d-%d", s.idCounter, now.UnixNano()),
		Title:       title,
		Description: description,
		Status:      StatusPending,
		CreatedAt:   now,
		UpdatedAt:   now,
	}
	s.tasks[task.ID] = task
	s.idCounter++
	return task
}

func (s *taskStore) updateStatus(id string, status TaskStatus) (Task, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	task, ok := s.tasks[id]
	if !ok {
		return Task{}, errors.New("task not found")
	}

	if status != StatusPending && status != StatusDone {
		return Task{}, errors.New("invalid status")
	}

	task.Status = status
	task.UpdatedAt = time.Now().UTC()
	s.tasks[id] = task
	return task, nil
}

func parsePagination(r *http.Request) (page int, limit int, err error) {
	page = 1
	limit = defaultLimit

	if pageParam := r.URL.Query().Get("page"); pageParam != "" {
		page, err = strconv.Atoi(pageParam)
		if err != nil || page < 1 {
			return 0, 0, errors.New("page must be a positive integer")
		}
	}

	if limitParam := r.URL.Query().Get("limit"); limitParam != "" {
		limit, err = strconv.Atoi(limitParam)
		if err != nil || limit < 1 {
			return 0, 0, errors.New("limit must be a positive integer")
		}
		if limit > maxLimit {
			limit = maxLimit
		}
	}

	return page, limit, nil
}

func main() {
	store := newTaskStore()
	mux := http.NewServeMux()

	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet {
			writeError(w, http.StatusMethodNotAllowed, "method not allowed")
			return
		}
		writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	})

	mux.HandleFunc("/tasks", func(w http.ResponseWriter, r *http.Request) {
		enableCORS(w)
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}

		switch r.Method {
		case http.MethodGet:
			page, limit, err := parsePagination(r)
			if err != nil {
				writeError(w, http.StatusBadRequest, err.Error())
				return
			}
			writeJSON(w, http.StatusOK, store.listPaginated(page, limit))
		case http.MethodPost:
			var payload createTaskRequest
			if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
				writeError(w, http.StatusBadRequest, "invalid request body")
				return
			}

			title := strings.TrimSpace(payload.Title)
			description := strings.TrimSpace(payload.Description)
			if title == "" || description == "" {
				writeError(w, http.StatusBadRequest, "title and description are required")
				return
			}

			task := store.create(title, description)
			writeJSON(w, http.StatusCreated, task)
		default:
			writeError(w, http.StatusMethodNotAllowed, "method not allowed")
		}
	})

	mux.HandleFunc("/tasks/", func(w http.ResponseWriter, r *http.Request) {
		enableCORS(w)
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}

		id := strings.TrimPrefix(r.URL.Path, "/tasks/")
		if id == "" {
			writeError(w, http.StatusBadRequest, "task id is required")
			return
		}

		switch r.Method {
		case http.MethodGet:
			task, ok := store.get(id)
			if !ok {
				writeError(w, http.StatusNotFound, "task not found")
				return
			}
			writeJSON(w, http.StatusOK, task)
		case http.MethodPatch:
			var payload updateTaskRequest
			if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
				writeError(w, http.StatusBadRequest, "invalid request body")
				return
			}

			task, err := store.updateStatus(id, payload.Status)
			if err != nil {
				if err.Error() == "task not found" {
					writeError(w, http.StatusNotFound, err.Error())
					return
				}
				writeError(w, http.StatusBadRequest, err.Error())
				return
			}
			writeJSON(w, http.StatusOK, task)
		default:
			writeError(w, http.StatusMethodNotAllowed, "method not allowed")
		}
	})

	server := &http.Server{
		Addr:    ":8080",
		Handler: mux,
	}

	log.Println("Task Tracker API running on http://localhost:8080")
	if err := server.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
		log.Fatal(err)
	}
}

func enableCORS(w http.ResponseWriter) {
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PATCH, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, errorResponse{Error: message})
}
