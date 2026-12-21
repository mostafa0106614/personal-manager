import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/services/profile_services.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/core/storage/profile_storage.dart';
import 'package:dio/dio.dart';
import 'package:test1/core/storage/secure_storage.dart';
import 'package:test1/core/utils/jwt_utils.dart';

final profileProvider = FutureProvider<ProfileModel>((ref) async {
  final authStatus = ref.watch(authProvider);
  final authNotifier = ref.read(authProvider.notifier);
  final generation = authNotifier.sessionGeneration;

  bool isCurrentSession() //true there is no logging out  or changing the session since the provider start
  {
    return !authNotifier.isLoggingOut &&
        authNotifier.sessionGeneration == generation;
  }
  void checkSession() {
    if (!isCurrentSession()) {
      throw Exception('Session is no longer active');
    }
  }
  if (authStatus != AuthStatus.authenticated &&
      authStatus != AuthStatus.offline) {
    throw Exception('No active session found');
  }


  checkSession();

  final accessToken = await SecureStorage.getAccessToken();

  checkSession();

  if (accessToken == null || accessToken.isEmpty) {
    throw Exception('No active session found');
  }

  final userId = JwtUtils.getUserId(accessToken);

  if (userId == null) {
    throw Exception('Invalid session');
  }

  try {
    final profileService = ProfileServices();
    final profile = await profileService.getProfile();

    checkSession();
    if (profile.id != userId) {
      throw Exception('Profile does not match current user');
    }
    await ProfileStorage.saveProfile(profile);

    checkSession();

    return profile;
  } on DioException catch (error) {
    final isNetworkError =
        error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout;
    if (isNetworkError) {
      final cachedProfile = await ProfileStorage.getProfile();

      if (isCurrentSession() &&
          cachedProfile != null &&
          cachedProfile.id == userId) {
        return cachedProfile;
      }
    }
    rethrow;
  }
});
