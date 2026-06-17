import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tirtamas_task_manager/core/network/dio_client.dart';
import 'package:tirtamas_task_manager/data/datasources/task_local_datasource.dart';
import 'package:tirtamas_task_manager/data/datasources/task_remote_datasource.dart';
import 'package:tirtamas_task_manager/data/repositories/task_repository_impl.dart';
import 'package:tirtamas_task_manager/domain/repositories/task_repository.dart';
import 'package:tirtamas_task_manager/domain/usecases/create_task.dart';
import 'package:tirtamas_task_manager/domain/usecases/get_task_by_id.dart';
import 'package:tirtamas_task_manager/domain/usecases/get_tasks.dart';
import 'package:tirtamas_task_manager/domain/usecases/update_task_status.dart';
import 'package:tirtamas_task_manager/presentation/add_task/bloc/add_task_bloc.dart';
import 'package:tirtamas_task_manager/presentation/task_detail/bloc/task_detail_bloc.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  sl
    ..registerLazySingleton<SharedPreferences>(() => sharedPreferences)
    ..registerLazySingleton(DioClient.new)
    ..registerLazySingleton<TaskRemoteDataSource>(
      () => TaskRemoteDataSourceImpl(sl<DioClient>().dio),
    )
    ..registerLazySingleton<TaskLocalDataSource>(
      () => TaskLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TaskRepository>(
      () => TaskRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
      ),
    )
    ..registerLazySingleton(() => GetTasks(sl()))
    ..registerLazySingleton(() => GetTaskById(sl()))
    ..registerLazySingleton(() => CreateTask(sl()))
    ..registerLazySingleton(() => UpdateTaskStatus(sl()))
    ..registerFactory(() => TaskListBloc(getTasks: sl()))
    ..registerFactory(() => AddTaskBloc(createTask: sl()))
    ..registerFactory(() => TaskDetailBloc(
          getTaskById: sl(),
          updateTaskStatus: sl(),
        ));
}
