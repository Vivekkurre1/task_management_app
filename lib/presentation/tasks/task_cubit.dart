import 'package:bloc/bloc.dart';
import 'package:task_management_app/data/models/task_model.dart';
import 'package:task_management_app/domain/repositories/task_repository.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final bool hasMore;
  TaskLoaded(this.tasks, {this.hasMore = false});
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository _repository;
  int _currentPage = 1;
  final int _limit = 10;
  List<TaskModel> tasks = [];
  String? _currentStatusFilter;
  String? _currentSearchTerm;

  TaskCubit(this._repository) : super(TaskInitial());

  Future<void> fetchTasks({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      tasks = [];
      emit(TaskLoading());
    } else if (state is TaskLoading) {
      return;
    } else if (state is TaskLoaded &&
        !(tasks.isEmpty || (state as TaskLoaded).hasMore)) {
      return;
    } else if (state is TaskLoaded && tasks.isNotEmpty && !isRefresh) {
    } else {
      emit(TaskLoading());
    }

    try {
      final response = await _repository.fetchTasks(
        page: _currentPage,
        limit: _limit,
        status: _currentStatusFilter,
        search: _currentSearchTerm,
      );

      final newTasks = (response['data'] as List)
          .map((json) => TaskModel.fromJson(json))
          .toList();

      tasks.addAll(newTasks);
      _currentPage++;
      final totalPages = response['pagination']['totalPages'];

      emit(TaskLoaded(List.from(tasks), hasMore: _currentPage <= totalPages));
    } on Exception catch (e) {
      if (tasks.isEmpty) {
        emit(TaskInitial());
      }
      emit(TaskError(e.toString()));
    }
  }

  Future<void> toggleTask(String id) async {
    try {
      final updatedTask = await _repository.toggleTaskStatus(id);
      final index = tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        tasks[index] = updatedTask;
        if (state is TaskLoaded) {
          emit(
            TaskLoaded(
              List.from(tasks),
              hasMore: (state as TaskLoaded).hasMore,
            ),
          );
        }
      }
    } on Exception catch (e) {
      emit(TaskError(e.toString()));
      fetchTasks(isRefresh: true);
    }
  }

  Future<void> addTask(String title, String? description) async {
    try {
      await _repository.createTask(title, description);
      await fetchTasks(isRefresh: true);
    } on Exception catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> updateTask(
    String id,
    String title,
    String? description,
    String status,
  ) async {
    try {
      final updatedTask = await _repository.updateTask(
        id,
        title,
        description,
        status,
      );

      final index = tasks.indexWhere((task) => task.id == id);
      if (index != -1) {
        tasks[index] = updatedTask;
        if (state is TaskLoaded) {
          emit(
            TaskLoaded(
              List.from(tasks),
              hasMore: (state as TaskLoaded).hasMore,
            ),
          );
        }
      }
    } on Exception catch (e) {
      emit(TaskError(e.toString()));
      fetchTasks(isRefresh: true);
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      tasks.removeWhere((task) => task.id == id);
      if (state is TaskLoaded) {
        emit(
          TaskLoaded(List.from(tasks), hasMore: (state as TaskLoaded).hasMore),
        );
      }
    } on Exception catch (e) {
      emit(TaskError(e.toString()));
      fetchTasks(isRefresh: true);
    }
  }

  void applyFilter(String? status, String? search) {
    _currentStatusFilter = status;
    _currentSearchTerm = search;
    fetchTasks(isRefresh: true);
  }
}
