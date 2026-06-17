import 'package:tirtamas_task_manager/core/constants/pagination_constants.dart';
import 'package:tirtamas_task_manager/core/errors/exceptions.dart';
import 'package:tirtamas_task_manager/core/errors/failures.dart';
import 'package:tirtamas_task_manager/data/datasources/task_local_datasource.dart';
import 'package:tirtamas_task_manager/data/datasources/task_remote_datasource.dart';
import 'package:tirtamas_task_manager/data/models/task_model.dart';
import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({
    required TaskRemoteDataSource remoteDataSource,
    required TaskLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final TaskRemoteDataSource _remoteDataSource;
  final TaskLocalDataSource _localDataSource;

  @override
  Future<PaginatedTasks> getTasks({
    required int page,
    required int limit,
  }) async {
    try {
      final result = await _remoteDataSource.getTasks(page: page, limit: limit);
      if (page == 1) {
        await _cacheFirstPage(
          result.tasks.map(TaskModel.fromEntity).toList(),
        );
      }
      return result;
    } on NetworkException {
      return _getCachedPage(page: page, limit: limit);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<Task> getTaskById(String id) async {
    try {
      return await _remoteDataSource.getTaskById(id);
    } on NotFoundException catch (error) {
      throw NotFoundFailure(error.message);
    } on NetworkException {
      try {
        final cached = await _localDataSource.getCachedTasks();
        return cached.firstWhere((task) => task.id == id);
      } on CacheException {
        throw const NetworkFailure();
      } catch (_) {
        throw const NotFoundFailure();
      }
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<Task> createTask({
    required String title,
    required String description,
  }) async {
    try {
      final task = await _remoteDataSource.createTask(
        title: title,
        description: description,
      );
      await _refreshCache();
      return task;
    } on NetworkException {
      throw const NetworkFailure();
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<Task> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      final task = await _remoteDataSource.updateTaskStatus(id: id, status: status);
      await _refreshCache();
      return task;
    } on NotFoundException catch (error) {
      throw NotFoundFailure(error.message);
    } on NetworkException {
      throw const NetworkFailure();
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  Future<void> _cacheFirstPage(List<TaskModel> tasks) async {
    try {
      await _localDataSource.cacheTasks(tasks);
    } catch (_) {
      // Cache is best-effort.
    }
  }

  Future<PaginatedTasks> _getCachedPage({
    required int page,
    required int limit,
  }) async {
    try {
      final cached = await _localDataSource.getCachedTasks();
      final sorted = List<TaskModel>.from(cached)
        ..sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });

      final total = sorted.length;
      if (total == 0) {
        throw const NetworkFailure();
      }

      final start = (page - 1) * limit;
      if (start >= total) {
        return PaginatedTasks(
          tasks: const [],
          page: page,
          limit: limit,
          total: total,
          totalPages: (total + limit - 1) ~/ limit,
          hasMore: false,
        );
      }

      final end = start + limit > total ? total : start + limit;
      final totalPages = (total + limit - 1) ~/ limit;

      return PaginatedTasks(
        tasks: sorted.sublist(start, end),
        page: page,
        limit: limit,
        total: total,
        totalPages: totalPages,
        hasMore: page < totalPages,
      );
    } on CacheException {
      throw const NetworkFailure();
    }
  }

  Future<void> _refreshCache() async {
    try {
      final result = await _remoteDataSource.getTasks(
        page: 1,
        limit: PaginationConstants.defaultPageSize,
      );
      await _localDataSource.cacheTasks(
        result.tasks.map(TaskModel.fromEntity).toList(),
      );
    } catch (_) {
      // Cache refresh is best-effort after mutations.
    }
  }
}
