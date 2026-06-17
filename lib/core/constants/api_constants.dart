import 'package:tirtamas_task_manager/core/constants/api_config.dart';

class ApiConstants {
  static String get baseUrl => ApiConfig.baseUrl;
  static const String tasksEndpoint = '/tasks';
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
