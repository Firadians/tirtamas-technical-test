import 'package:dio/dio.dart';
import 'package:tirtamas_task_manager/core/constants/api_constants.dart';
import 'package:tirtamas_task_manager/core/errors/exceptions.dart';
import 'package:tirtamas_task_manager/data/models/paginated_tasks_model.dart';
import 'package:tirtamas_task_manager/data/models/task_model.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

abstract class TaskRemoteDataSource {
  Future<PaginatedTasksModel> getTasks({required int page, required int limit});
  Future<TaskModel> getTaskById(String id);
  Future<TaskModel> createTask({required String title, required String description});
  Future<TaskModel> updateTaskStatus({required String id, required TaskStatus status});
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  TaskRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedTasksModel> getTasks({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.tasksEndpoint,
        queryParameters: {'page': page, 'limit': limit},
      );
      return PaginatedTasksModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.tasksEndpoint}/$id');
      return TaskModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<TaskModel> createTask({
    required String title,
    required String description,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.tasksEndpoint,
        data: {'title': title, 'description': description},
      );
      return TaskModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<TaskModel> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      final response = await _dio.patch(
        '${ApiConstants.tasksEndpoint}/$id',
        data: {'status': status.name},
      );
      return TaskModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  Exception _mapDioException(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const NetworkException();
    }

    final statusCode = error.response?.statusCode;
    if (statusCode == 404) {
      return const NotFoundException();
    }

    final message = error.response?.data is Map<String, dynamic>
        ? (error.response!.data as Map<String, dynamic>)['error'] as String?
        : null;

    return ServerException(message ?? 'Server error occurred');
  }
}
