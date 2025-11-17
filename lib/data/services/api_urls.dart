import 'dart:io';

class ApiUrls {
  static String baseUrl = (Platform.isAndroid)
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';

  static String login = '$baseUrl/auth/login';
  static String register = '$baseUrl/auth/register';
  static String refresh = '$baseUrl/auth/refresh';
  static String logout = '$baseUrl/auth/logout';

  static String tasks = '$baseUrl/tasks';
  static String task(String id) => '$baseUrl/tasks/$id';
  static String deleteTask(String id) => '$baseUrl/tasks/$id';
  static String updateTask(String id) => '$baseUrl/tasks/$id';
  static String toggleTaskStatus(String id) => '$baseUrl/tasks/$id/toggle';
  static String createTask = '$baseUrl/tasks';
}
