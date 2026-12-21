import 'package:dio/dio.dart';
import 'package:test1/core/network/api_error_handler.dart';
import 'package:test1/core/network/dio_client.dart';
import 'package:test1/core/storage/secure_storage.dart';

class AuthServices {
  final Dio _dio = DioClient.dio;

  Future<Response<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/v1/signup',
        data: {
          "email": email,
          "password": password,
          "data": {"name": name},
        },
      );
      return response;
    } on DioException catch (error) {
      throw Exception(ApiErrorHandler.handle(error));
    }
  }

  Future<Response<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/v1/token',
        queryParameters: {'grant_type': 'password'},
        data: {"email": email, "password": password},
      );
      final accessToken = response.data?['access_token'];
      final refreshToken = response.data?['refresh_token'];
      await SecureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      return response;
    } on DioException catch (error) {
      throw Exception(ApiErrorHandler.handle(error));
    }
  }

  Future<void> logout() async {
    final accessToken = await SecureStorage.getAccessToken();

      try {
    if (accessToken != null && accessToken.isNotEmpty) {
        await _dio.post(
          '/auth/v1/logout',
          queryParameters: {'scope': 'local'},
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
      }
      } on DioException   {

      }finally{
        await SecureStorage.deleteTokens();
      }

  }

  Future<bool> validateSession() async {
    final accessToken = await SecureStorage.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      return await refreshSession();
    }
    try {
      await _dio.get(
        '/auth/v1/user',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      return true;
    } on DioException catch (error) {
      final data = error.response?.data;
      final statusCode = error.response?.statusCode;
      final errorCode = data is Map<String, dynamic>
          ? data['error_code'] ?? data['code']
          : null;

      if (statusCode == 401 || (statusCode == 403 && errorCode == 'bad_jwt')) {
        return await refreshSession();
      }

      rethrow;
    }
  }

  Future<bool> refreshSession() async {
    final refreshToken = await SecureStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/v1/token',
        queryParameters: {'grant_type': 'refresh_token'},
        data: {'refresh_token': refreshToken},
      );
      final newAccessToken = response.data?['access_token'];
      final newRefreshToken = response.data?['refresh_token'];
      await SecureStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );
      return true;
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errorCode = data['error_code'] ?? data['code'];

        switch (errorCode) {
          case 'refresh_token_not_found':
          case 'refresh_token_already_used':
          case 'session_not_found':
          case 'session_expired':
            return false;
        }
      }
      rethrow;
    }
  }
}
