import 'package:tirtamas_task_manager/core/constants/pagination_constants.dart';
import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';
import 'package:tirtamas_task_manager/domain/repositories/task_repository.dart';

class GetTasks {
  const GetTasks(this._repository);

  final TaskRepository _repository;

  Future<PaginatedTasks> call({
    int page = 1,
    int limit = PaginationConstants.defaultPageSize,
  }) {
    return _repository.getTasks(page: page, limit: limit);
  }
}
