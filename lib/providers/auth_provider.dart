import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/core/storage/avatar_storage.dart';
import 'package:test1/core/utils/jwt_utils.dart';
import 'package:test1/services/auth_services.dart';
import 'package:test1/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:test1/core/storage/profile_storage.dart';

enum AuthStatus { loading, authenticated, unauthenticated, offline, error }

class AuthNotifier extends Notifier<AuthStatus> {
  int _sessionGeneration = 0; // 0 start | 1 login | 1 Request to retrieve profile | 2 logout | 3 login again
  int get sessionGeneration => _sessionGeneration;

  bool _isLoggingOut = false;
  bool get isLoggingOut => _isLoggingOut;

  void setAuthenticated() {
    _sessionGeneration++;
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
        try {
          await ProfileStorage.deleteProfile();
        } finally {
          await AvatarStorage.deleteAvatar();
        }
        state = AuthStatus.unauthenticated;
        return;
      }
      final isValid = await _authServices.validateSession();
      if (isValid) {
        state = AuthStatus.authenticated;
      } else {
        await SecureStorage.deleteTokens();
        try {
          await ProfileStorage.deleteProfile();
        } finally {
          await AvatarStorage.deleteAvatar();
        }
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

  Future<void> logout() async {
    if (isLoggingOut) return;
    _isLoggingOut = true;
    _sessionGeneration++;
    try {
      await _authServices.logout();

      try {
        await ProfileStorage.deleteProfile();
      } finally {
        try {
          await AvatarStorage.deleteAvatar();
        } finally {
          state = AuthStatus.unauthenticated;
        }
      }
    } finally {
      _isLoggingOut = false;
    }
  }

  Future<void> expireSession(String sessionId) async {
    if (isLoggingOut) return;
    final generation = _sessionGeneration;
    final accessToken = await SecureStorage.getAccessToken();

    if (isLoggingOut || _sessionGeneration != generation) return;

    if (accessToken == null ||
        JwtUtils.getSessionId(accessToken) != sessionId) {
      return;
    }
    _isLoggingOut = true;
    _sessionGeneration++;
    try {
      await _authServices.logout(localOnly: true);
    } finally {
      try {
        await ProfileStorage.deleteProfile();
      } finally {
        try {
          await AvatarStorage.deleteAvatar();
        } finally {
          state =AuthStatus.unauthenticated;
          _isLoggingOut = false;
        }
      }
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthStatus>(
  AuthNotifier.new,
);
