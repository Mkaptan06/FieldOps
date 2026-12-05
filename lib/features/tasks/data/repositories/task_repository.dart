import 'package:field_ops/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:field_ops/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:field_ops/features/tasks/data/models/task_model.dart';

abstract class TaskRepository {
  Future<List<TaskModel>> getTasks();

  Future<void> updateTaskStatus(String taskId, TaskStatus taskStatus);
}

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;
  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });
  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final remoteTasks = await remoteDataSource.fetchTasks();
      await localDataSource.cacheTasks(remoteTasks);
      return remoteTasks;
    } catch (e) {
      return await localDataSource.getCachedTasks();
    }
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus taskStatus) async {
    await remoteDataSource.updateTaskStatus(taskId, taskStatus);
    final cachedTasks = await localDataSource.getCachedTasks();
    final updatedTasks = cachedTasks.map((task) {
      if (task.id == taskId) {
        return TaskModel(
          id: task.id,
          title: task.title,
          description: task.description,
          latitude: task.latitude,
          longitude: task.longitude,
          status: taskStatus,
        );
      }
      return task;
    }).toList();
    await localDataSource.cacheTasks(updatedTasks);
  }
}
