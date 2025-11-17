import 'package:flutter/material.dart';
import 'package:task_management_app/data/models/task_model.dart';
import 'package:task_management_app/data/services/api_client.dart';
import 'package:task_management_app/domain/repositories/task_repository.dart';
import 'package:task_management_app/presentation/tasks/task_cubit.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskModel? initialTask;

  const TaskFormScreen({super.key, this.initialTask});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _currentStatus;
  bool _isLoading = false;
  final cubit = TaskCubit(TaskRepository(ApiClient()));

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialTask?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialTask?.description ?? '',
    );
    _currentStatus = widget.initialTask?.status ?? 'PENDING';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.initialTask == null) {
        await cubit.addTask(_titleController.text, _descriptionController.text);
      } else {
        await cubit.updateTask(
          widget.initialTask!.id,
          _titleController.text,
          _descriptionController.text,
          _currentStatus,
        );
      }

      Navigator.of(context).pop();
      // Snackbar feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.initialTask == null ? 'Created' : 'Updated'} successfully!',
          ),
        ),
      );
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save task: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteTask() async {
    if (widget.initialTask == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await cubit.deleteTask(widget.initialTask!.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTask != null;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          if (isEditing)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16.0)),
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16.0)),
                  ),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              if (isEditing) ...[
                const Text(
                  'Status:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                DropdownButtonFormField<String>(
                  value: _currentStatus,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16.0)),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'PENDING',
                      child: Text(
                        'Pending',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'IN_PROGRESS',
                      child: Text(
                        'In Progress',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'COMPLETED',
                      child: Text(
                        'Completed',
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                  ],
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _currentStatus = newValue;
                      });
                    }
                  },
                ),
                const SizedBox(height: 30),
              ],

              // Save Button
              SizedBox(
                width: double.infinity,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _saveTask,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          isEditing ? 'SAVE CHANGES' : 'CREATE TASK',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
