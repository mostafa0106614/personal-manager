import 'package:dio/dio.dart';
import 'package:test1/core/network/api_error_handler.dart';
import 'package:test1/core/network/dio_client.dart';
import 'package:test1/core/storage/secure_storage.dart';

class AuthServices {
  final Dio _dio;
  AuthServices({Dio? dio}) : _dio = dio ?? DioClient.dio;
  static Future<bool>? _refreshFuture;

  static bool _isLoggingOut = false;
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

      if (accessToken is! String ||
          accessToken.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty) {
        throw Exception('Invalid authentication tokens');
      }

      await SecureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      return response;
    } on DioException catch (error) {
      throw Exception(ApiErrorHandler.handle(error));
    }
  }

  Future<void> logout({bool localOnly = false}) async {
    if (_isLoggingOut) return;

    _isLoggingOut = true;

   try {
     if (_refreshFuture != null) {
       try {
         await _refreshFuture!;
       } catch (_) {
       }
     }

      final accessToken = await SecureStorage.getAccessToken();

      try {
        if (!localOnly &&accessToken != null && accessToken.isNotEmpty) {
          await _dio.post(
            '/auth/v1/logout',
            queryParameters: {'scope': 'local'},
            options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
          );
        }
      } on DioException {
      } finally {
        await SecureStorage.deleteTokens();
      }
    }finally {
     _isLoggingOut = false;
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

  Future<bool> _performRefresh() async {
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

      if (newAccessToken is! String ||
          newAccessToken.isEmpty ||
          newRefreshToken is! String ||
          newRefreshToken.isEmpty) {
        throw Exception('Invalid authentication tokens');
      }
      await SecureStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );
      return true;
    } on DioException catch (error) {

      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errorCode = data['error_code'] ?? data['code'];

        if (error.response?.statusCode == 400 &&
            errorCode == 'validation_failed' &&
            data['msg'] == 'Refresh token is not valid') {
          return false;
        }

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

  Future<bool> refreshSession() async {
    if (_isLoggingOut) return false;
    if (_refreshFuture != null) {
      return await _refreshFuture!;
    }
    _refreshFuture = _performRefresh();
    try {
      return await _refreshFuture!;
    } finally {
      _refreshFuture = null;
    }
  }
}
