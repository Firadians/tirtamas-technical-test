import 'package:equatable/equatable.dart';

abstract class AddTaskEvent extends Equatable {
  const AddTaskEvent();

  @override
  List<Object?> get props => [];
}

class AddTaskSubmitted extends AddTaskEvent {
  const AddTaskSubmitted({required this.title, required this.description});

  final String title;
  final String description;

  @override
  List<Object?> get props => [title, description];
}

class AddTaskReset extends AddTaskEvent {
  const AddTaskReset();
}
