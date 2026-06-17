import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/domain/repositories/task_repository.dart';

class UpdateTaskStatus {
  const UpdateTaskStatus(this._repository);

  final TaskRepository _repository;

  Future<Task> call({required String id, required TaskStatus status}) {
    return _repository.updateTaskStatus(id: id, status: status);
  }
}
