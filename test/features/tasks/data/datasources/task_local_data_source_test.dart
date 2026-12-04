import 'package:field_ops/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<TaskModel> tasks = [
    TaskModel(
      id: 'task_001',
      title: 'Market alışverişi',
      description: 'Haftalık market alışverişini yap',
      latitude: 36.8969,
      longitude: 30.7133,
      status: TaskStatus.pending,
    ),
    TaskModel(
      id: 'task_002',
      title: 'Eczaneye git',
      description: 'İlaçları al',
      latitude: 36.8969,
      longitude: 30.7133,
      status: TaskStatus.completed,
    ),
  ];
  group('Datasources Test', () {
    test('Kaydetme Kontrolü', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final taskService = TaskLocalDataSourceImpl(prefs);
      await taskService.cacheTasks(tasks);
      final result = await taskService.getCachedTasks();
      expect(result.length, 2);
      expect(result.first.id, 'task_001');
    });

    test('Boş Hafıza Kontrolü', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final taskService = TaskLocalDataSourceImpl(prefs);
      final result = await taskService.getCachedTasks();
      expect(result, isEmpty);
    });
  });
}
