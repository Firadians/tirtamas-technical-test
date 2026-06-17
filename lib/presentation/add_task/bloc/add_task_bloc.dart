import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/core/errors/failures.dart';
import 'package:tirtamas_task_manager/domain/usecases/create_task.dart';
import 'package:tirtamas_task_manager/presentation/add_task/bloc/add_task_event.dart';
import 'package:tirtamas_task_manager/presentation/add_task/bloc/add_task_state.dart';

class AddTaskBloc extends Bloc<AddTaskEvent, AddTaskState> {
  AddTaskBloc({required CreateTask createTask})
      : _createTask = createTask,
        super(const AddTaskState()) {
    on<AddTaskSubmitted>(_onSubmitted);
    on<AddTaskReset>(_onReset);
  }

  final CreateTask _createTask;

  Future<void> _onSubmitted(
    AddTaskSubmitted event,
    Emitter<AddTaskState> emit,
  ) async {
    emit(state.copyWith(status: AddTaskStatus.submitting, clearError: true));

    try {
      final task = await _createTask(
        title: event.title.trim(),
        description: event.description.trim(),
      );
      emit(
        state.copyWith(
          status: AddTaskStatus.success,
          createdTask: task,
          clearError: true,
        ),
      );
    } on NetworkFailure catch (failure) {
      emit(
        state.copyWith(
          status: AddTaskStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } on ServerFailure catch (failure) {
      emit(
        state.copyWith(
          status: AddTaskStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AddTaskStatus.failure,
          errorMessage: AppStrings.genericError,
        ),
      );
    }
  }

  void _onReset(AddTaskReset event, Emitter<AddTaskState> emit) {
    emit(const AddTaskState());
  }
}
