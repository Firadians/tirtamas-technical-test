import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

abstract class TaskRepository {
  Future<PaginatedTasks> getTasks({required int page, required int limit});
  Future<Task> getTaskById(String id);
  Future<Task> createTask({required String title, required String description});
  Future<Task> updateTaskStatus({required String id, required TaskStatus status});
}
