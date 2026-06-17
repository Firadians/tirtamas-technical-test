import 'package:equatable/equatable.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

enum AddTaskStatus { initial, submitting, success, failure }

class AddTaskState extends Equatable {
  const AddTaskState({
    this.status = AddTaskStatus.initial,
    this.createdTask,
    this.errorMessage,
  });

  final AddTaskStatus status;
  final Task? createdTask;
  final String? errorMessage;

  AddTaskState copyWith({
    AddTaskStatus? status,
    Task? createdTask,
    String? errorMessage,
    bool clearError = false,
    bool clearTask = false,
  }) {
    return AddTaskState(
      status: status ?? this.status,
      createdTask: clearTask ? null : (createdTask ?? this.createdTask),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, createdTask, errorMessage];
}
