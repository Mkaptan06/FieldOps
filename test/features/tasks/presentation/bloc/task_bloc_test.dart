import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:field_ops/features/tasks/data/repositories/task_repository.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_event.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_state.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTaskRepository implements TaskRepository {
  bool shouldThrowError = false;
  List<TaskModel> mockTasks = [];

  @override
  Future<List<TaskModel>> getTasks() async {
    if (shouldThrowError) {
      throw Exception('Görevler getirilemedi');
    }
    return mockTasks;
  }

  @override
  Future<void> updateTaskStatus(String taskID, TaskStatus taskStatus) async {
    if (shouldThrowError) {
      throw Exception('Durum güncellenemedi');
    }
  }
}

void main() {
  group('Task Bloc', () {
    late FakeTaskRepository fakeRepository;
    late TaskBloc taskBloc;

    setUp(() {
      fakeRepository = FakeTaskRepository();
      taskBloc = TaskBloc(taskRepository: fakeRepository);
    });

    tearDown(() async {
      await taskBloc.close();
    });
    test('Başlangıç Durumu', () {
      expect(taskBloc.state, isA<TaskInitial>());
    });

    test('Başarılı Yükleme', () async {
      fakeRepository.mockTasks = [
        TaskModel(
          id: 'task_001',
          title: 'Offline Görev',
          description: 'Cache üzerinden gelen görev',
          latitude: 36.89,
          longitude: 30.71,
          status: TaskStatus.pending,
        ),
      ];
      expectLater(
        taskBloc.stream,
        emitsInOrder([isA<TaskLoading>(), isA<TaskLoaded>()]),
      );
      taskBloc.add(LoadTasksEvent());
    });
    test('Hatalı Yükleme', () async {
      fakeRepository.shouldThrowError = true;
      expectLater(
        taskBloc.stream,
        emitsInOrder([isA<TaskLoading>(), isA<TaskError>()]),
      );
      taskBloc.add(LoadTasksEvent());
    });
  });
}
