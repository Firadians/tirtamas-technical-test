import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tirtamas_task_manager/domain/entities/paginated_tasks.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';
import 'package:tirtamas_task_manager/domain/usecases/get_tasks.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_bloc.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_event.dart';
import 'package:tirtamas_task_manager/presentation/tasks/bloc/task_list_state.dart';

class MockGetTasks extends Mock implements GetTasks {}

void main() {
  late MockGetTasks mockGetTasks;
  late TaskListBloc bloc;

  const pageOneTasks = [
    Task(
      id: '1',
      title: 'Task 1',
      description: 'Description 1',
      status: TaskStatus.pending,
    ),
  ];

  const pageTwoTasks = [
    Task(
      id: '2',
      title: 'Task 2',
      description: 'Description 2',
      status: TaskStatus.done,
    ),
  ];

  const pageOneResult = PaginatedTasks(
    tasks: pageOneTasks,
    page: 1,
    limit: 10,
    total: 2,
    totalPages: 2,
    hasMore: true,
  );

  const pageTwoResult = PaginatedTasks(
    tasks: pageTwoTasks,
    page: 2,
    limit: 10,
    total: 2,
    totalPages: 2,
    hasMore: false,
  );

  setUp(() {
    mockGetTasks = MockGetTasks();
    bloc = TaskListBloc(getTasks: mockGetTasks);
  });

  tearDown(() => bloc.close());

  test('initial state is TaskListState', () {
    expect(bloc.state, const TaskListState());
  });

  blocTest<TaskListBloc, TaskListState>(
    'emits [loading, success] when first page is fetched',
    build: () {
      when(
        () => mockGetTasks(page: 1, limit: 10),
      ).thenAnswer((_) async => pageOneResult);
      return bloc;
    },
    act: (bloc) => bloc.add(const TaskListStarted()),
    expect: () => [
      const TaskListState(
        status: TaskListStatus.loading,
        currentPage: 0,
        hasMore: true,
      ),
      const TaskListState(
        status: TaskListStatus.success,
        tasks: pageOneTasks,
        currentPage: 1,
        hasMore: true,
        total: 2,
      ),
    ],
  );

  blocTest<TaskListBloc, TaskListState>(
    'appends next page when load more is triggered',
    build: () {
      when(
        () => mockGetTasks(page: 1, limit: 10),
      ).thenAnswer((_) async => pageOneResult);
      when(
        () => mockGetTasks(page: 2, limit: 10),
      ).thenAnswer((_) async => pageTwoResult);
      return bloc;
    },
    seed: () => const TaskListState(
      status: TaskListStatus.success,
      tasks: pageOneTasks,
      currentPage: 1,
      hasMore: true,
      total: 2,
    ),
    act: (bloc) => bloc.add(const TaskListLoadMore()),
    expect: () => [
      const TaskListState(
        status: TaskListStatus.success,
        tasks: pageOneTasks,
        currentPage: 1,
        hasMore: true,
        total: 2,
        isLoadingMore: true,
      ),
      const TaskListState(
        status: TaskListStatus.success,
        tasks: [...pageOneTasks, ...pageTwoTasks],
        currentPage: 2,
        hasMore: false,
        total: 2,
        isLoadingMore: false,
      ),
    ],
  );
}
