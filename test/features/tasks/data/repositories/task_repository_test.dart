import 'package:field_ops/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:field_ops/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:field_ops/features/tasks/data/repositories/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLocalDataSource implements TaskLocalDataSource {
  List<TaskModel> cachedTasks = [];

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    cachedTasks = tasks;
  }

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    return cachedTasks;
  }
}

class FakeRemoteDataSource implements TaskRemoteDataSource {
  bool shouldThrowError = false;
  List<TaskModel> remoteTasks = [];
  bool isUpdateCalled = false;
  @override
  Future<List<TaskModel>> fetchTasks() async {
    if (shouldThrowError) {
      throw Exception('Sunucu hatası');
    }
    return remoteTasks;
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus taskStatus) async {
    if (shouldThrowError) {
      throw Exception('Güncelleme hatası');
    }
    isUpdateCalled = true;
  }
}

void main() {
  final fakeRemote = FakeRemoteDataSource();
  final fakeLocal = FakeLocalDataSource();

  final repository = TaskRepositoryImpl(
    remoteDataSource: fakeRemote,
    localDataSource: fakeLocal,
  );
  group('Task Repository Test', () {
    test('Çevrimiçi Durum', () async {
      fakeRemote.remoteTasks = [
        TaskModel(
          id: '1',
          title: 'Saha Kontrolü',
          description: 'Antalya merkez saha kontrolü yapılacak.',
          latitude: 36.8969,
          longitude: 30.7133,
          status: TaskStatus.pending,
        ),
        TaskModel(
          id: '2',
          title: 'Ekipman Kontrolü',
          description: 'Saha ekipmanlarının kontrolü yapılacak.',
          latitude: 36.8841,
          longitude: 30.7056,
          status: TaskStatus.inProgress,
        ),
      ];
      final result = await repository.getTasks();
      expect(result.length, 2);
      expect(fakeLocal.cachedTasks.length, 2);
    });
    test('Çevrimdışı Durum', () async {
      fakeRemote.shouldThrowError = true;
      fakeLocal.cachedTasks = [
        TaskModel(
          id: '3',
          title: 'Offline Görev',
          description: 'Cache üzerinden gelen görev',
          latitude: 36.89,
          longitude: 30.71,
          status: TaskStatus.pending,
        ),
      ];
      final result = await repository.getTasks();
      expect(result.length, 1);
      expect(result.first.id, '3');
    });
    test('Durum Güncelleme', () async {
      fakeRemote.shouldThrowError = false;
      fakeLocal.cachedTasks = [
        TaskModel(
          id: 'task_001',
          title: 'Offline Görev',
          description: 'Cache üzerinden gelen görev',
          latitude: 36.89,
          longitude: 30.71,
          status: TaskStatus.pending,
        ),
      ];
      await repository.updateTaskStatus('task_001', TaskStatus.completed);
      expect(fakeRemote.isUpdateCalled, true);
      expect(fakeLocal.cachedTasks.first.status, TaskStatus.completed);
    });
  });
}
