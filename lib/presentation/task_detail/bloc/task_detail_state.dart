import 'package:equatable/equatable.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

enum TaskDetailStatus { initial, loading, success, failure, updating }

class TaskDetailState extends Equatable {
  const TaskDetailState({
    this.status = TaskDetailStatus.initial,
    this.task,
    this.errorMessage,
    this.wasUpdated = false,
  });

  final TaskDetailStatus status;
  final Task? task;
  final String? errorMessage;
  final bool wasUpdated;

  TaskDetailState copyWith({
    TaskDetailStatus? status,
    Task? task,
    String? errorMessage,
    bool? wasUpdated,
    bool clearError = false,
  }) {
    return TaskDetailState(
      status: status ?? this.status,
      task: task ?? this.task,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      wasUpdated: wasUpdated ?? this.wasUpdated,
    );
  }

  @override
  List<Object?> get props => [status, task, errorMessage, wasUpdated];
}
