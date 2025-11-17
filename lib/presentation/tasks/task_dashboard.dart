import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management_app/domain/repositories/auth_repository.dart';
import 'package:task_management_app/domain/repositories/task_repository.dart';
import 'package:task_management_app/presentation/tasks/task_form.dart';
import 'package:task_management_app/presentation/tasks/task_cubit.dart';

class TaskDashboard extends StatelessWidget {
  const TaskDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TaskCubit(context.read<TaskRepository>())..fetchTasks(),
      child: TaskDashboardView(),
    );
  }
}

class TaskDashboardView extends StatelessWidget {
  const TaskDashboardView({super.key});

  Future<void> _logout(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(backgroundColor: Colors.white),
      ),
    );
    await context.read<AuthRepository>().logout();
    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('My Tasks'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Error: ${state.message.replaceFirst('Exception: ', '')}',
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TaskLoading &&
              (context.read<TaskCubit>().tasks.isEmpty)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TaskError && context.read<TaskCubit>().tasks.isEmpty) {
            return Center(
              child: Text('Could not load tasks. Error: ${(state).message}'),
            );
          }

          final tasks = context.read<TaskCubit>().tasks;

          return RefreshIndicator(
            onRefresh: () =>
                context.read<TaskCubit>().fetchTasks(isRefresh: true),
            child: ListView.builder(
              itemCount:
                  tasks.length + (state is TaskLoaded && state.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= tasks.length) {
                  if (state is TaskLoaded && state.hasMore) {
                    context.read<TaskCubit>().fetchTasks();
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }

                final task = tasks[index];
                return Dismissible(
                  key: Key(task.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) {
                    context.read<TaskCubit>().deleteTask(task.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${task.title} deleted')),
                    );
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20.0),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: ListTile(
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.status == 'COMPLETED'
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(task.description ?? 'No description'),
                    trailing: Checkbox(
                      value: task.status == 'COMPLETED',
                      onChanged: (bool? newValue) {
                        context.read<TaskCubit>().toggleTask(task.id);
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskFormScreen(initialTask: task),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 7, 60, 103),
          foregroundColor: Colors.white,
        ),
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const TaskFormScreen()));
        },
        child: Text("Add Task"),
      ),
    );
  }
}
