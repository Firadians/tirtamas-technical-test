import 'package:tirtamas_task_manager/data/models/task_model.dart';
import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';

class PaginatedTasksModel extends PaginatedTasks {
  const PaginatedTasksModel({
    required super.tasks,
    required super.page,
    required super.limit,
    required super.total,
    required super.totalPages,
    required super.hasMore,
  });

  factory PaginatedTasksModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>;
    return PaginatedTasksModel(
      tasks: data
          .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int,
      limit: json['limit'] as int,
      total: json['total'] as int,
      totalPages: json['total_pages'] as int,
      hasMore: json['has_more'] as bool,
    );
  }
}
