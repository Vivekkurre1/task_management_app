import 'package:dio/dio.dart';
import 'package:task_management_app/domain/repositories/auth_repository.dart';

class AuthInterceptor extends Interceptor {
  final List<String> skipTokenUrls = ["/auth/login", "/auth/register"];
  final Dio dio;
  AuthRepository authRepository;

  AuthInterceptor(this.dio, this.authRepository);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // // 1. हर request में Access Token जोड़ें
    // final accessToken = await authRepository.getAccessToken();
    // if (accessToken != null) {
    //   options.headers['Authorization'] = 'Bearer $accessToken';
    // }
    // super.onRequest(options, handler);
    bool requireToken = !skipTokenUrls.contains(options.path);
    final accessToken = await authRepository.getAccessToken();

    if (requireToken && accessToken != null) {
      options.headers["Authorization"] = "Bearer $accessToken";
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await authRepository.getRefreshToken();
      if (refreshToken == null) {
        return handler.reject(err);
      }

      try {
        final refreshResponse = await dio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
          options: Options(headers: {'Authorization': ''}),
        );

        final newAccessToken = refreshResponse.data['accessToken'] as String;
        await authRepository.saveTokens(newAccessToken, refreshToken);

        final RequestOptions originalOptions = err.response!.requestOptions;
        originalOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        final response = await dio.fetch(originalOptions);
        return handler.resolve(response);
      } catch (e) {
        await authRepository.deleteTokens();
        return handler.reject(err);
      }
    }
    super.onError(err, handler);
  }
}
