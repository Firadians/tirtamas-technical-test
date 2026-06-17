import 'package:equatable/equatable.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

class PaginatedTasks extends Equatable {
  const PaginatedTasks({
    required this.tasks,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasMore,
  });

  final List<Task> tasks;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasMore;

  @override
  List<Object?> get props => [tasks, page, limit, total, totalPages, hasMore];
}
