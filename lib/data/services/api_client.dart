import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:task_management_app/data/services/api_urls.dart';
import 'package:task_management_app/data/services/auth_interceptor.dart';
import 'package:task_management_app/domain/repositories/auth_repository.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiUrls.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    dio.interceptors.add(AuthInterceptor(dio, AuthRepository()));
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }
}
