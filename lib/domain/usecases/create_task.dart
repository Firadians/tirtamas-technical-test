import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/domain/repositories/task_repository.dart';

class CreateTask {
  const CreateTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call({required String title, required String description}) {
    return _repository.createTask(title: title, description: description);
  }
}
