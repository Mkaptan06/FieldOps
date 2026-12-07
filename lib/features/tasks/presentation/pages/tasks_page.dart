import 'package:field_ops/features/tasks/data/models/task_model.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_event.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FieldOps - Saha Görevleri"),

        backgroundColor: Colors.teal,

        actions: [
          IconButton(
            icon: Icon(Icons.refresh_outlined),
            onPressed: () {
              context.read<TaskBloc>().add(LoadTasksEvent());
            },
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskInitial || state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TaskError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.message,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TaskBloc>().add(LoadTasksEvent());
                    },
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            );
          }
          if (state is TaskLoaded) {
            if (state.tasks.isEmpty) {
              return const Center(
                child: Text('Atanmış aktif göreviniz bulunmuyor.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.tasks.length,
              itemBuilder: (context, index) {
                final task = state.tasks[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      task.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.description),
                        const SizedBox(height: 4),
                        Text(
                          'Konum: ${task.latitude} , ${task.longitude} • Durum: ${task.status.name}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<TaskStatus>(
                      onSelected: (selectedStatus) {
                        context.read<TaskBloc>().add(
                          UpdateTaskStatusEvent(
                            taskId: task.id,
                            newStatus: selectedStatus,
                          ),
                        );
                      },
                      itemBuilder: (context) => TaskStatus.values.map((status) {
                        return PopupMenuItem(
                          value: status,
                          child: Text(status.name.toUpperCase()),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
