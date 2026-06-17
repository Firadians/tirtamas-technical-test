import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tirtamas_task_manager/core/constants/app_strings.dart';
import 'package:tirtamas_task_manager/core/router/app_router.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_bloc.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_event.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_state.dart';
import 'package:tirtamas_task_manager/presentation/tasks/widgets/task_card.dart';
import 'package:tirtamas_task_manager/presentation/widgets/empty_view.dart';
import 'package:tirtamas_task_manager/presentation/widgets/error_view.dart';
import 'package:tirtamas_task_manager/presentation/widgets/loading_view.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 200) {
      context.read<TaskListBloc>().add(const TaskListLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.taskListTitle),
        actions: [
          BlocBuilder<TaskListBloc, TaskListState>(
            buildWhen: (previous, current) => previous.total != current.total,
            builder: (context, state) {
              if (state.total == 0) return const SizedBox.shrink();
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '${state.tasks.length}/${state.total}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              );
            },
          ),
          IconButton(
            onPressed: () {
              context.read<TaskListBloc>().add(const TaskListRefreshed());
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocConsumer<TaskListBloc, TaskListState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.status == TaskListStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
          }
        },
        builder: (context, state) {
          if (state.status == TaskListStatus.loading && state.tasks.isEmpty) {
            return const LoadingView();
          }

          if (state.status == TaskListStatus.failure && state.tasks.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? AppStrings.genericError,
              onRetry: () {
                context.read<TaskListBloc>().add(const TaskListStarted());
              },
            );
          }

          if (state.tasks.isEmpty) {
            return const EmptyView(
              title: AppStrings.noTasks,
              subtitle: AppStrings.noTasksSubtitle,
            );
          }

          final itemCount = state.tasks.length + (state.isLoadingMore ? 1 : 0);

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TaskListBloc>().add(const TaskListRefreshed());
              await context.read<TaskListBloc>().stream.firstWhere(
                    (s) => !s.isLoadingMore && s.status != TaskListStatus.loading,
                  );
            },
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= state.tasks.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final task = state.tasks[index];
                return TaskCard(
                  task: task,
                  onTap: () async {
                    final wasUpdated = await context.push<bool>(
                      AppRoutes.taskDetail(task.id),
                    );
                    if (wasUpdated == true && context.mounted) {
                      context.read<TaskListBloc>().add(const TaskListRefreshed());
                    }
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await context.push<bool>(AppRoutes.addTask);
          if (created == true && context.mounted) {
            context.read<TaskListBloc>().add(const TaskListRefreshed());
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
