import 'package:equatable/equatable.dart';

abstract class TaskDetailEvent extends Equatable {
  const TaskDetailEvent();

  @override
  List<Object?> get props => [];
}

class TaskDetailStarted extends TaskDetailEvent {
  const TaskDetailStarted(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class TaskDetailStatusToggled extends TaskDetailEvent {
  const TaskDetailStatusToggled();
}
