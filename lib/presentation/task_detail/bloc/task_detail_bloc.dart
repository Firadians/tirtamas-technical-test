import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/core/errors/failures.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/domain/usecases/get_task_by_id.dart';
import 'package:tirtamas_task_manager/domain/usecases/update_task_status.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_event.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_state.dart';

class TaskDetailBloc extends Bloc<TaskDetailEvent, TaskDetailState> {
  TaskDetailBloc({
    required GetTaskById getTaskById,
    required UpdateTaskStatus updateTaskStatus,
  })  : _getTaskById = getTaskById,
        _updateTaskStatus = updateTaskStatus,
        super(const TaskDetailState()) {
    on<TaskDetailStarted>(_onStarted);
    on<TaskDetailStatusToggled>(_onStatusToggled);
  }

  final GetTaskById _getTaskById;
  final UpdateTaskStatus _updateTaskStatus;

  Future<void> _onStarted(
    TaskDetailStarted event,
    Emitter<TaskDetailState> emit,
  ) async {
    emit(state.copyWith(status: TaskDetailStatus.loading, clearError: true));

    try {
      final task = await _getTaskById(event.taskId);
      emit(
        state.copyWith(
          status: TaskDetailStatus.success,
          task: task,
          clearError: true,
        ),
      );
    } on NotFoundFailure catch (failure) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } on NetworkFailure catch (failure) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } on ServerFailure catch (failure) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.failure,
          errorMessage: AppStrings.genericError,
        ),
      );
    }
  }

  Future<void> _onStatusToggled(
    TaskDetailStatusToggled event,
    Emitter<TaskDetailState> emit,
  ) async {
    final currentTask = state.task;
    if (currentTask == null) return;

    final newStatus =
        currentTask.isDone ? TaskStatus.pending : TaskStatus.done;

    emit(state.copyWith(status: TaskDetailStatus.updating, clearError: true));

    try {
      final updatedTask = await _updateTaskStatus(
        id: currentTask.id,
        status: newStatus,
      );
      emit(
        state.copyWith(
          status: TaskDetailStatus.success,
          task: updatedTask,
          wasUpdated: true,
          clearError: true,
        ),
      );
    } on NetworkFailure catch (failure) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.success,
          errorMessage: failure.message,
        ),
      );
    } on ServerFailure catch (failure) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.success,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: TaskDetailStatus.success,
          errorMessage: AppStrings.genericError,
        ),
      );
    }
  }
}
