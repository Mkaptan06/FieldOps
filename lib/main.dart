import 'package:field_ops/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:field_ops/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:field_ops/features/tasks/data/repositories/task_repository.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:field_ops/features/tasks/presentation/bloc/task_event.dart';
import 'package:field_ops/features/tasks/presentation/pages/tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final httpClient = http.Client();
  final localDataSource = TaskLocalDataSourceImpl(prefs);
  final remoteDataSource = TaskRemoteDataSourceImpl(httpClient);
  final taskRepository = TaskRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );
  runApp(FieldOpsApp(taskRepository: taskRepository));
}

class FieldOpsApp extends StatelessWidget {
  final TaskRepository taskRepository;

  const FieldOpsApp({super.key, required this.taskRepository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TaskBloc(taskRepository: taskRepository)..add(LoadTasksEvent()),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TasksPage(),
      ),
    );
  }
}
