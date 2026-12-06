import 'package:field_ops/features/tasks/data/repositories/task_repository.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_event.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;

  TaskBloc({required this.taskRepository}) : super(TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<UpdateTaskStatusEvent>(_onUpdateTaskStatus);
  }

  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      final tasks = await taskRepository.getTasks();
      emit(TaskLoaded(tasks: tasks));
    } catch (e) {
      emit(TaskError(message: 'Görevler yüklenirken bir hata oluştu'));
    }
  }

  Future<void> _onUpdateTaskStatus(
    UpdateTaskStatusEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskRepository.updateTaskStatus(event.taskId, event.newStatus);
      final updatedTasks = await taskRepository.getTasks();
      emit(TaskLoaded(tasks: updatedTasks));
    } catch (e) {
      emit(TaskError(message: 'Görev durumu güncellenemedi'));
    }
  }
}
