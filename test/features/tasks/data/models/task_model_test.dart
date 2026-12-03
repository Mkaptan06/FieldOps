import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Map<String, dynamic> json = {
    'id': 'task_001',
    'title': 'Market alışverişi',
    'description': 'Haftalık market alışverişini yap',
    'latitude': 36.8969,
    'longitude': 30.7133,
    'status': 'pending',
  };
  final Map<String, dynamic> jsonTwo = {
    'id': 'task_001',
    'title': 'Market alışverişi',
    'description': 'Haftalık market alışverişini yap',
    'latitude': 36.8969,
    'longitude': 30.7133,
    'status': null,
  };

  final Map<String, dynamic> jsonThree = {
    'id': 'task_001',
    'title': 'Market alışverişi',
    'description': 'Haftalık market alışverişini yap',
    'latitude': 36.8969,
    'longitude': 30.7133,
    'status': 'cancelled',
  };

  final test_task = TaskModel(
    id: 'task_001',
    title: 'Market alışverişi',
    description: 'Alışveriş yap',
    latitude: 36.8969,
    longitude: 30.7133,
    status: TaskStatus.pending,
  );

  group('TaskModel', () {
    test('Geçerli Json Dönüşümü', () {
      final task = TaskModel.fromJson(json);
      expect(task.id, 'task_001');
      expect(task.title, 'Market alışverişi');
      expect(task.description, 'Haftalık market alışverişini yap');
      expect(task.latitude, 36.8969);
      expect(task.longitude, 30.7133);
      expect(task.status, TaskStatus.pending);
    });

    test('Null kontrolü', () {
      final task = TaskModel.fromJson(jsonTwo);
      expect(task.status, TaskStatus.pending);
    });

    test('Cancelled kontrolü', () {
      final task = TaskModel.fromJson(jsonThree);
      expect(task.status, TaskStatus.pending);
    });

    test('Geçerli TaskModel Dönüşümü', () {
      final json = test_task.toJson();
      expect(json['id'], 'task_001');
      expect(json['title'], 'Market alışverişi');
      expect(json['description'], 'Alışveriş yap');
      expect(json['latitude'], 36.8969);
      expect(json['longitude'], 30.7133);
      expect(json['status'], 'pending');
    });
  });
}
