import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/services/auth_services.dart';
import 'package:test1/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

enum AuthStatus { loading, authenticated, unauthenticated, offline, error }

class AuthNotifier extends Notifier<AuthStatus> {
  void setAuthenticated() {
    state = AuthStatus.authenticated;
  }
  final AuthServices _authServices = AuthServices();
  @override
  AuthStatus build() {
    return AuthStatus.loading;
  }

  Future<void> restoreSession() async {
    state = AuthStatus.loading;

    try {
      final accessToken = await SecureStorage.getAccessToken();
      final refreshToken = await SecureStorage.getRefreshToken();
      if ((accessToken == null || accessToken.isEmpty) &&
          (refreshToken == null || refreshToken.isEmpty)) {
        state = AuthStatus.unauthenticated;
        return;
      }
      final isValid = await _authServices.validateSession();
      if (isValid) {
        state = AuthStatus.authenticated;
      } else {
        await SecureStorage.deleteTokens();
        state = AuthStatus.unauthenticated;
      }
    } on DioException catch (error) {
      switch (error.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          state = AuthStatus.offline;
          break;
        default:
          state = AuthStatus.error;
      }
    } catch (error) {
      state = AuthStatus.error;
    }
  }
Future<void> logout()async{
  await _authServices.logout();
  state = AuthStatus.unauthenticated;
}
}

final authProvider = NotifierProvider<AuthNotifier, AuthStatus>(
  AuthNotifier.new,
);
