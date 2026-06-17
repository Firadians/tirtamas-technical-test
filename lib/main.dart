import 'package:flutter/material.dart';
import 'package:tirtamas_task_manager/app.dart';
import 'package:tirtamas_task_manager/core/di/injection.dart';
import 'package:tirtamas_task_manager/core/router/router_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final router = createAppRouter();
  runApp(TaskTrackerApp(router: router));
}
