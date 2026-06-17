import 'package:equatable/equatable.dart';

abstract class TaskListEvent extends Equatable {
  const TaskListEvent();

  @override
  List<Object?> get props => [];
}

class TaskListStarted extends TaskListEvent {
  const TaskListStarted();
}

class TaskListRefreshed extends TaskListEvent {
  const TaskListRefreshed();
}

class TaskListLoadMore extends TaskListEvent {
  const TaskListLoadMore();
}
