import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:task_management_app/data/models/auth_token_model.dart';
import 'package:task_management_app/data/services/api_client.dart';
import 'package:task_management_app/data/services/api_urls.dart';

const _storage = FlutterSecureStorage();

class AuthRepository {
  late ApiClient apiClient;

  AuthRepository();

  void setApiClient(ApiClient client) {
    apiClient = client;
  }

  // Secure Storage Handlers
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.write(key: 'accessToken', value: accessToken);
    await _storage.write(key: 'refreshToken', value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: 'accessToken');

  Future<String?> getRefreshToken() => _storage.read(key: 'refreshToken');

  Future<void> deleteTokens() => _storage.deleteAll();

  // --- API Calls ---

  // Registration
  Future<AuthTokenModel> register(String email, String password) async {
    try {
      final response = await ApiClient().dio.post(
        ApiUrls.register,
        data: {'email': email, 'password': password},
      );

      final tokenModel = AuthTokenModel.fromJson(response.data);

      await saveTokens(tokenModel.accessToken, tokenModel.refreshToken);
      return tokenModel;
    } on DioException catch (e) {
      debugPrint(e.message);
    }
    throw Exception('Registration failed');
  }

  // Login
  Future<AuthTokenModel> login(String email, String password) async {
    try {
      final response = await ApiClient().dio.post(
        ApiUrls.login,
        data: {'email': email, 'password': password},
      );

      final tokenModel = AuthTokenModel.fromJson(response.data);
      await saveTokens(tokenModel.accessToken, tokenModel.refreshToken);
      return tokenModel;
    } on DioException catch (e) {
      debugPrint(e.message);
    }
    throw Exception('Login failed');
  }

  // Logout
  Future<void> logout() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken != null) {
      try {
        await apiClient.dio.post(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      } catch (e) {
        debugPrint('Logout API call failed: $e');
      }
    }
    await deleteTokens();
  }

  // Token Refresh
  Future<String> refreshAccessToken(String refreshToken) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      return response.data['accessToken'];
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Token refresh failed');
    }
  }
}
