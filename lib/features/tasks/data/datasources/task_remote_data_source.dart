import 'dart:convert';

import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:http/http.dart' as http;

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> fetchTasks();

  Future<void> updateTaskStatus(String taskId, TaskStatus taskstatus);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final http.Client client;

  TaskRemoteDataSourceImpl(this.client);
  static const String _baseUrl = 'https://example.com/todos';

  @override
  Future<List<TaskModel>> fetchTasks() async {
    final response = await client.get(Uri.parse(_baseUrl));

    if (response.statusCode != 200) {
      throw Exception('Görevler Getirilemedi!');
    } else {
      final List<dynamic> jsonList = jsonDecode(response.body);

      return jsonList.map((json) => TaskModel.fromJson(json)).toList();
    }
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus taskStatus) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$taskId'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'status': taskStatus.name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Görev durumu güncellenemedi');
    } else {}
  }
}
