import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/core/constants/pagination_constants.dart';
import 'package:tirtamas_task_manager/core/errors/failures.dart';
import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';
import 'package:tirtamas_task_manager/domain/usecases/get_tasks.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_event.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_state.dart';

class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc({required GetTasks getTasks})
      : _getTasks = getTasks,
        super(const TaskListState()) {
    on<TaskListStarted>(_onStarted);
    on<TaskListRefreshed>(_onRefreshed);
    on<TaskListLoadMore>(_onLoadMore);
  }

  final GetTasks _getTasks;

  Future<void> _onStarted(
    TaskListStarted event,
    Emitter<TaskListState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TaskListStatus.loading,
        clearError: true,
        currentPage: 0,
        hasMore: true,
        isLoadingMore: false,
      ),
    );
    await _fetchPage(emit, page: 1, append: false);
  }

  Future<void> _onRefreshed(
    TaskListRefreshed event,
    Emitter<TaskListState> emit,
  ) async {
    await _fetchPage(emit, page: 1, append: false, showLoading: false);
  }

  Future<void> _onLoadMore(
    TaskListLoadMore event,
    Emitter<TaskListState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore || state.status == TaskListStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    await _fetchPage(
      emit,
      page: state.currentPage + 1,
      append: true,
      showLoading: false,
    );
  }

  Future<void> _fetchPage(
    Emitter<TaskListState> emit, {
    required int page,
    required bool append,
    bool showLoading = true,
  }) async {
    if (showLoading && !append) {
      emit(state.copyWith(status: TaskListStatus.loading, clearError: true));
    }

    try {
      final result = await _getTasks(
        page: page,
        limit: PaginationConstants.defaultPageSize,
      );
      _emitSuccess(emit, result: result, append: append);
    } on NetworkFailure catch (failure) {
      _emitFailure(
        emit,
        message: failure.message,
        append: append,
        useCachedFallback: true,
      );
    } on ServerFailure catch (failure) {
      _emitFailure(emit, message: failure.message, append: append);
    } catch (_) {
      _emitFailure(
        emit,
        message: AppStrings.genericError,
        append: append,
      );
    }
  }

  void _emitSuccess(
    Emitter<TaskListState> emit, {
    required PaginatedTasks result,
    required bool append,
  }) {
    final tasks = append ? [...state.tasks, ...result.tasks] : result.tasks;

    emit(
      state.copyWith(
        status: TaskListStatus.success,
        tasks: tasks,
        currentPage: result.page,
        hasMore: result.hasMore,
        total: result.total,
        isLoadingMore: false,
        isFromCache: false,
        clearError: true,
      ),
    );
  }

  void _emitFailure(
    Emitter<TaskListState> emit, {
    required String message,
    required bool append,
    bool useCachedFallback = false,
  }) {
    if (append) {
      emit(
        state.copyWith(
          status: TaskListStatus.success,
          isLoadingMore: false,
          errorMessage: message,
        ),
      );
      return;
    }

    final hasExistingTasks = state.tasks.isNotEmpty;
    emit(
      state.copyWith(
        status: hasExistingTasks && useCachedFallback
            ? TaskListStatus.success
            : TaskListStatus.failure,
        isLoadingMore: false,
        errorMessage: message,
        isFromCache: hasExistingTasks && useCachedFallback,
      ),
    );
  }
}
