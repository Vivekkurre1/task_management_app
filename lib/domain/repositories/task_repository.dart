import 'package:dio/dio.dart';
import 'package:task_management_app/data/models/task_model.dart';
import 'package:task_management_app/data/services/api_client.dart';
import 'package:task_management_app/data/services/api_urls.dart';

class TaskRepository {
  final ApiClient apiClient;

  TaskRepository(this.apiClient);

  Map<String, dynamic> _extractPagedData(Response response) {
    return {
      'data': response.data['data'],
      'pagination': response.data['pagination'],
    };
  }

  Future<Map<String, dynamic>> fetchTasks({
    required int page,
    required int limit,
    String? status,
    String? search,
  }) async {
    try {
      final response = await apiClient.dio.get(
        '/tasks',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
          if (search != null) 'search': search,
        },
      );
      return _extractPagedData(response);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to fetch tasks');
    }
  }

  Future<TaskModel> createTask(String title, String? description) async {
    try {
      final response = await apiClient.dio.post(
        ApiUrls.createTask,
        data: {'title': title, 'description': description, 'status': 'PENDING'},
      );
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to create task');
    }
  }

  Future<TaskModel> updateTask(
    String id,
    String title,
    String? description,
    String? status,
  ) async {
    try {
      final response = await apiClient.dio.patch(
        '/tasks/$id',
        data: {'title': title, 'description': description, 'status': status},
      );
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to update task');
    }
  }

  Future<TaskModel> toggleTaskStatus(String id) async {
    try {
      final response = await apiClient.dio.patch('/tasks/$id/toggle');
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['error'] ?? 'Failed to toggle task status',
      );
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await apiClient.dio.delete(ApiUrls.deleteTask(id));
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to delete task');
    }
  }
}
