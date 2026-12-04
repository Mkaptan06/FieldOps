import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

abstract class TaskLocalDataSource {
  Future<void> cacheTasks(List<TaskModel> tasks);

  Future<List<TaskModel>> getCachedTasks();
}

const String cachedTasksKey = 'CACHED_TASKS';

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final SharedPreferences sharedPreferences;

  TaskLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final taskMaps = tasks.map((task) => task.toJson()).toList();

    final jsonString = jsonEncode(taskMaps);
    await sharedPreferences.setString(cachedTasksKey, jsonString);
  }

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final jsonString = sharedPreferences.getString(cachedTasksKey);
    if (jsonString != null) {
      List<dynamic> decodeList = jsonDecode(jsonString);

      return decodeList
          .map<TaskModel>((item) => TaskModel.fromJson(item))
          .toList();
    }
    return [];
  }
}
