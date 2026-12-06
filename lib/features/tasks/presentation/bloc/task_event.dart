import 'package:field_ops/features/tasks/data/models/task_model.dart';

sealed class TaskEvent {}

class LoadTasksEvent extends TaskEvent {}

class UpdateTaskStatusEvent extends TaskEvent {
  final String taskId;
  final TaskStatus newStatus;

  UpdateTaskStatusEvent({required this.taskId, required this.newStatus});
}
