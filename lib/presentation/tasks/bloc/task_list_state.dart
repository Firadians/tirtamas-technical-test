import 'package:equatable/equatable.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

enum TaskListStatus { initial, loading, success, failure }

class TaskListState extends Equatable {
  const TaskListState({
    this.status = TaskListStatus.initial,
    this.tasks = const [],
    this.errorMessage,
    this.isFromCache = false,
    this.currentPage = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.total = 0,
  });

  final TaskListStatus status;
  final List<Task> tasks;
  final String? errorMessage;
  final bool isFromCache;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final int total;

  TaskListState copyWith({
    TaskListStatus? status,
    List<Task>? tasks,
    String? errorMessage,
    bool? isFromCache,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    int? total,
    bool clearError = false,
  }) {
    return TaskListState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isFromCache: isFromCache ?? this.isFromCache,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [
        status,
        tasks,
        errorMessage,
        isFromCache,
        currentPage,
        hasMore,
        isLoadingMore,
        total,
      ];
}
