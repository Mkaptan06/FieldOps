import 'dart:convert';

import 'package:field_ops/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final mockClient = MockClient((request) async {
    return http.Response.bytes(
      utf8.encode(
        jsonEncode([
          {
            'id': 'task_001',
            'title': 'Market alışverişi',
            'description': 'Haftalık market alışverişini yap',
            'latitude': 36.8969,
            'longitude': 30.7133,
            'status': 'pending',
          },
        ]),
      ),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  final mockClientTwo = MockClient((request) async {
    return http.Response.bytes(
      utf8.encode('Sunucu Hatası'),
      404,
      headers: {'content-type': 'text/plain; charset=utf-8'},
    );
  });
  final dataSource = TaskRemoteDataSourceImpl(mockClient);
  final dataSourceTwo = TaskRemoteDataSourceImpl(mockClientTwo);
  group('Task Remote Data Source Test', () {
    test('Başarılı Görev Çekme', () async {
      final tasks = await dataSource.fetchTasks();
      expect(tasks, isA<List<TaskModel>>());
      expect(tasks.length, 1);
      expect(tasks[0].id, 'task_001');
      expect(tasks[0].title, 'Market alışverişi');
      expect(tasks[0].status, TaskStatus.pending);
    });
    test('Sunucu Hatası', () async {
      expect(() => dataSourceTwo.fetchTasks(), throwsException);
    });
    test('Başarılı Görev Güncelleme', () async {
      await dataSource.updateTaskStatus('task_001', TaskStatus.inProgress);
    });
  });
}
