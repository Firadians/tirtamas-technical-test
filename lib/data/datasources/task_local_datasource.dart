import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tirtamas_task_manager/core/errors/exceptions.dart';
import 'package:tirtamas_task_manager/data/models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> clearCache();
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  TaskLocalDataSourceImpl(this._prefs);

  static const String _tasksCacheKey = 'cached_tasks';

  final SharedPreferences _prefs;

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final jsonString = _prefs.getString(_tasksCacheKey);
    if (jsonString == null) {
      throw const CacheException('No cached tasks found');
    }

    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    final success = await _prefs.setString(_tasksCacheKey, encoded);
    if (!success) {
      throw const CacheException('Failed to cache tasks');
    }
  }

  @override
  Future<void> clearCache() async {
    await _prefs.remove(_tasksCacheKey);
  }
}
