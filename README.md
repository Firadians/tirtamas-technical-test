# Task Tracker App

A Flutter task management application built for a technical assessment. It demonstrates layered architecture, BLoC state management, GoRouter navigation, and REST API integration with a simple Golang backend.

## Features

- View task list (title, short description, status)
- Add new tasks with form validation
- View full task details
- Toggle task status between **Pending** and **Done**
- Loading, empty, and error states
- Pull-to-refresh on task list
- Infinite scroll pagination (10 items per page)
- Local caching with offline fallback (SharedPreferences)

## Tech Stack

| Layer | Technology |
|-------|------------|
| UI | Flutter (Material 3) |
| State Management | `flutter_bloc` (BLoC pattern) |
| Navigation | `go_router` |
| Networking | `dio` |
| DI | `get_it` |
| Local Cache | `shared_preferences` |
| Backend | Golang (stdlib HTTP server) |

## Project Structure

```
lib/
├── core/                 # Shared utilities
│   ├── constants/
│   ├── di/               # Dependency injection
│   ├── errors/
│   ├── network/
│   ├── router/           # GoRouter setup
│   └── theme/
├── data/                 # Data layer
│   ├── datasources/      # Remote & local sources
│   ├── models/
│   └── repositories/
├── domain/               # Business logic
│   ├── entities/
│   ├── repositories/     # Abstract contracts
│   └── usecases/
└── presentation/         # UI layer
    ├── tasks/            # Task list feature
    ├── add_task/         # Add task feature
    ├── task_detail/      # Task detail feature
    └── widgets/          # Reusable widgets
```

## Architecture

The app follows a **layered architecture** inspired by Clean Architecture, without over-engineering:

1. **Presentation** — UI widgets and BLoCs. BLoCs handle events, call use cases, and emit states.
2. **Domain** — Pure business entities, repository contracts, and use cases. No Flutter or HTTP dependencies.
3. **Data** — Repository implementations, API client (Dio), models, and local cache.

Data flows: `UI → BLoC → UseCase → Repository → DataSource → API`

## State Management: Why BLoC?

**BLoC** was chosen because:

- **Predictable state flow** — Events in, states out. Easy to trace and debug.
- **Testability** — BLoCs are plain Dart classes, testable with `bloc_test` without widget tree.
- **Separation of concerns** — UI only renders state; business logic stays in BLoC/use cases.
- **Scalability** — Each feature has its own BLoC (`TaskListBloc`, `AddTaskBloc`, `TaskDetailBloc`), making it straightforward to add features without coupling.

## Navigation: Why GoRouter?

**GoRouter** provides declarative, URL-based routing which:

- Supports deep linking out of the box
- Keeps route definitions centralized
- Allows per-route BLoC provisioning via `BlocProvider` in route builders
- Scales well as the app grows (nested routes, redirects, etc.)

## Getting Started

### Prerequisites

- Flutter SDK 3.7+
- Go 1.22+ (for backend)
- Docker (optional, for containerized backend)

### 1. Start the Backend

**Option A — Docker (recommended)**

> **Note:** Make sure **Docker Desktop is running** before you run the command below.  
> If you see `Cannot connect to the Docker daemon`, open Docker Desktop from Applications and wait until it shows **Running**, then try again.

```bash
cd backend
docker compose up --build
```

**Option B — Run locally**

```bash
cd backend
go mod tidy
go run .
```

The API will be available at `http://localhost:8080`.

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/tasks?page=1&limit=10` | List tasks (paginated) |
| POST | `/tasks` | Create a task |
| GET | `/tasks/:id` | Get task detail |
| PATCH | `/tasks/:id` | Update task status |
| GET | `/health` | Health check |

**Pagination query params**

| Param | Default | Description |
|-------|---------|-------------|
| `page` | `1` | Page number (1-based) |
| `limit` | `10` | Items per page (max `50`) |

Example response:

```json
{
  "data": [...],
  "page": 1,
  "limit": 10,
  "total": 25,
  "total_pages": 3,
  "has_more": true
}
```

The backend ships with **25 seed tasks** so pagination can be tested immediately.

### 2. Run the Flutter App

```bash
flutter pub get
flutter run
```

**Platform notes:**

- **iOS Simulator / macOS / Web** — uses `http://localhost:8080`
- **Android Emulator** — uses `http://10.0.2.2:8080` (configured automatically)
- **Physical device** — use your machine's local IP, e.g. `http://192.168.1.10:8080`

### Simulator cannot reach localhost?

If the simulator/emulator still cannot connect to the local backend (common on some setups), use **ngrok** to expose your local API:

1. Start the backend first (Docker or `go run .`).
2. In a new terminal, tunnel port `8080`:

```bash
ngrok http 8080
```

3. Copy the forwarding URL from ngrok (e.g. `https://abc123.ngrok-free.app`).
4. Update the base URL in `lib/core/constants/api_config.dart`:

```dart
class ApiConfig {
  static String get baseUrl {
    return 'https://abc123.ngrok-free.app'; // your ngrok URL
  }
}
```

5. Hot restart the Flutter app (`R` in terminal, or full restart).

> Use the **HTTPS** ngrok URL without a trailing slash.  
> Free ngrok URLs change each time you restart ngrok — update `api_config.dart` when that happens.

### 3. Run Tests

```bash
flutter test
```

### 4. Release Build (optional)

Runs tests and analyze first, then builds APK and AAB only if both pass:

```bash
./scripts/build_release.sh
```

## API Configuration

Base URL is resolved in `lib/core/constants/api_config.dart`.

| Environment | Default base URL |
|-------------|------------------|
| iOS Simulator / macOS / Web | `http://localhost:8080` |
| Android Emulator | `http://10.0.2.2:8080` |
| Physical device | Your machine's LAN IP |
| ngrok fallback | Your ngrok HTTPS URL |

For physical devices or ngrok, edit `api_config.dart` and set the appropriate URL. See [Simulator cannot reach localhost?](#simulator-cannot-reach-localhost) above.

## Demo

Screenshots and screen recording are in the [`demo/`](demo/) folder.

### Screen recording

[app-demo.mp4](demo/app-demo.mp4) — full walkthrough: task list, pagination, add task, task detail, and status update.

### Screenshots

| Task list (pagination) | Add task (validation) | Task detail (status toggle) |
|------------------------|----------------------|----------------------------|
| ![Task list](demo/task-list.jpeg) | ![Add task validation](demo/add-task-validation.jpeg) | ![Task detail](demo/task-detail.jpeg) |

**Task list** — paginated list with status chips and `10/26` counter.

**Add task** — form validation when title/description are empty.

**Task detail** — full task info with Mark as Done / Pending action.

## Requirements Checklist

Assessment coverage against the technical test document.

### Main requirements

| Requirement | Status |
|-------------|--------|
| Task list (title, short description, status) | Done |
| Add task with form validation | Done |
| Task detail page | Done |
| Update status (Done / Pending) | Done |

### Technical requirements

| Requirement | Status |
|-------------|--------|
| Layered architecture (presentation / domain / data) | Done |
| State management (BLoC) | Done |
| Navigation (GoRouter) | Done |
| API: GET tasks (paginated) | Done |
| API: POST task | Done |
| API: PATCH status | Done |
| Loading / empty / error states | Done |
| Basic responsive layout | Done |

### Submission requirements

| Requirement | Status |
|-------------|--------|
| Source code | Done |
| README (setup, architecture, state management) | Done |
| Demo (screenshots / screen recording) | Done — see [Demo](#demo) |

### Bonus points

| Bonus | Status |
|-------|--------|
| Local caching (SharedPreferences) | Done |
| Offline support (read fallback) | Done |
| Unit tests | Done |
| Widget tests | Done |
| Infinite scroll / pagination | Done |
| Docker backend | Done |
| Golang backend | Done |
| Reusable widget system | Done |
| Release build script (test → analyze → APK/AAB) | Done |
| CI/CD (GitHub Actions) | Not included — local script only |

## License

Private — for technical assessment purposes.
