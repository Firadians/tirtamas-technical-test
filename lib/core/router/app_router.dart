class AppRoutes {
  static const String tasks = '/';
  static const String addTask = '/tasks/add';
  static const String taskDetailPath = '/tasks/:id';

  static String taskDetail(String id) => '/tasks/$id';
}
