import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tirtamas_task_manager/core/di/injection.dart';
import 'package:tirtamas_task_manager/core/router/app_router.dart';
import 'package:tirtamas_task_manager/presentation/add_task/bloc/add_task_bloc.dart';
import 'package:tirtamas_task_manager/presentation/add_task/bloc/add_task_event.dart';
import 'package:tirtamas_task_manager/presentation/add_task/pages/add_task_page.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_bloc.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_event.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/pages/task_detail_page.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_bloc.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_event.dart';
import 'package:tirtamas_task_manager/presentation/tasks/pages/task_list_page.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.tasks,
    routes: [
      GoRoute(
        path: AppRoutes.tasks,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<TaskListBloc>()..add(const TaskListStarted()),
          child: const TaskListPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.addTask,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<AddTaskBloc>()..add(const AddTaskReset()),
          child: const AddTaskPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.taskDetailPath,
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return BlocProvider(
            create: (_) => sl<TaskDetailBloc>()..add(TaskDetailStarted(taskId)),
            child: TaskDetailPage(taskId: taskId),
          );
        },
      ),
    ],
  );
}
