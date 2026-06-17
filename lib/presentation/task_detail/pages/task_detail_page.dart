import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_bloc.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_event.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_state.dart';
import 'package:tirtamas_task_manager/presentation/widgets/error_view.dart';
import 'package:tirtamas_task_manager/presentation/widgets/loading_view.dart';
import 'package:tirtamas_task_manager/presentation/widgets/task_status_chip.dart';

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return _TaskDetailView(taskId: taskId);
  }
}

class _TaskDetailView extends StatelessWidget {
  const _TaskDetailView({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final wasUpdated = context.read<TaskDetailBloc>().state.wasUpdated;
        context.pop(wasUpdated);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.taskDetailTitle)),
        body: BlocConsumer<TaskDetailBloc, TaskDetailState>(
        listener: (context, state) {
          if (state.errorMessage != null &&
              state.status == TaskDetailStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == TaskDetailStatus.loading ||
              state.status == TaskDetailStatus.initial) {
            return const LoadingView();
          }

          if (state.status == TaskDetailStatus.failure) {
            return ErrorView(
              message: state.errorMessage ?? AppStrings.genericError,
              onRetry: () {
                context.read<TaskDetailBloc>().add(TaskDetailStarted(taskId));
              },
            );
          }

          final task = state.task;
          if (task == null) {
            return const ErrorView(message: AppStrings.genericError);
          }

          final isUpdating = state.status == TaskDetailStatus.updating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TaskStatusChip(status: task.status),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppStrings.descriptionLabel,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (task.createdAt != null) ...[
                          const SizedBox(height: 16),
                          _MetaRow(
                            label: 'Created',
                            value: _formatDate(task.createdAt!),
                          ),
                        ],
                        if (task.updatedAt != null) ...[
                          const SizedBox(height: 8),
                          _MetaRow(
                            label: 'Updated',
                            value: _formatDate(task.updatedAt!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: isUpdating
                      ? null
                      : () {
                          context
                              .read<TaskDetailBloc>()
                              .add(const TaskDetailStatusToggled());
                        },
                  icon: isUpdating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          task.isDone
                              ? Icons.pending_actions
                              : Icons.check_circle_outline,
                        ),
                  label: Text(
                    task.isDone
                        ? AppStrings.markPending
                        : AppStrings.markDone,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        Text(value, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
