import 'package:dio/dio.dart';
import 'package:test1/core/storage/secure_storage.dart';
import 'package:test1/services/auth_services.dart';
import 'package:test1/core/utils/jwt_utils.dart';


class AuthInterceptor extends Interceptor {
  final Future<void> Function(String sessionId) onSessionExpired;  final Dio _dio;
  final AuthServices _authServices;

  AuthInterceptor(
      Dio dio, {
        required this.onSessionExpired,
      }) : _dio = dio,
        _authServices = AuthServices(dio: dio);
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (options.path.startsWith("/rest/v1/")) {
        final accessToken = await SecureStorage.getAccessToken();
        if (accessToken == null || accessToken.isEmpty) {
          handler.reject(
            DioException(
              requestOptions: options,
              message: 'No active session found',
            ),
          );
          return;
        }
        final expectedSessionId = options.extra['expected_session_id'];
        if (expectedSessionId != null &&
            JwtUtils.getSessionId(accessToken) != expectedSessionId) {
          handler.reject(DioException(
            requestOptions: options,
            message: 'Session has changed',
          ));
          return;
        }
        if (options.extra['auth_retried'] == true) {
          final previousAuthorization = options.headers['Authorization'];
          final currentSessionId = JwtUtils.getSessionId(accessToken);
          if (currentSessionId == null ||
              previousAuthorization is! String ||
              !previousAuthorization.startsWith('Bearer ') ||
              JwtUtils.getSessionId(previousAuthorization.substring(7)) !=
                  currentSessionId) {
            handler.reject(
              DioException(
                requestOptions: options,
                message: 'Session has changed',
              ),
            );
            return;
          }
        }

          options.headers['Authorization'] = 'Bearer $accessToken';

      }
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: error,
          message: 'Failed to read access token',
        ),
      );
      return;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;
    final statusCode = err.response?.statusCode;

    if (!requestOptions.path.startsWith('/rest/v1/') || statusCode != 401) {
      handler.next(err);
      return;
    }

    if (requestOptions.extra['auth_retried'] == true) {
      handler.next(err);
      return;
    }
    try {
      final failedAuthorization = requestOptions.headers['Authorization'];

      final currentAccessToken = await SecureStorage.getAccessToken();

      if (currentAccessToken == null || currentAccessToken.isEmpty) {
        handler.next(err);
        return;
      }
      if (failedAuthorization is! String ||
          !failedAuthorization.startsWith('Bearer ')) {
        handler.next(err);
        return;
      }

      final failedToken = failedAuthorization.substring(7);

      final failedSessionId = JwtUtils.getSessionId(failedToken);
      final currentSessionId = JwtUtils.getSessionId(currentAccessToken);

      if (failedSessionId == null ||
          currentSessionId == null ||
          failedSessionId != currentSessionId) {
        handler.next(err);
        return;
      }

      if (failedToken == currentAccessToken) {
        final isRefreshed = await _authServices.refreshSession();

        if (!isRefreshed) {
          await onSessionExpired(failedSessionId);
          handler.next(err);
          return;
        }
      }
      final accessToken = await SecureStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        handler.next(err);
        return;
      }

      if (JwtUtils.getSessionId(accessToken) != failedSessionId) {
        handler.next(err);
        return;
      }

      requestOptions.extra['auth_retried'] = true;
      requestOptions.headers['Authorization'] = 'Bearer $accessToken';
      final response = await _dio.fetch(requestOptions);
      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    } catch (error) {
      handler.next(
        DioException(
          requestOptions: requestOptions,
          error: error,
          type: DioExceptionType.unknown,
          message: 'Failed to refresh session',
        ),
      );
    }
  }


}
