import 'package:dio/dio.dart';

import 'package:test1/core/network/auth_interceptor.dart';

class DioClient {
  static const String _baseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String _publishableKey =
  String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      headers: {'apikey': _publishableKey},
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static void initialize({
    required Future<void> Function(String sessionId) onSessionExpired,
  }) {
    if (dio.interceptors.any((item) => item is AuthInterceptor)) {
      return;
    }

    dio.interceptors.add(
      AuthInterceptor(
        dio,
        onSessionExpired: onSessionExpired,
      ),
    );
  }
}
