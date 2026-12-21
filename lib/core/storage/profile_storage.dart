import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:test1/data/profile_model.dart';

class ProfileStorage {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const String _profileKey = 'user_profile';
  static Future<void> _pendingOperation = Future<void>.value();

  static Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _pendingOperation.then((_) => operation());

    _pendingOperation = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return result;
  }

  static Future<void> saveProfile(ProfileModel profile) async {
    return _enqueue<void>(() async {
      final profileJson = jsonEncode(profile.toJson());
      await _prefs.setString(_profileKey, profileJson);
    });
  }

  static Future<ProfileModel?> getProfile()  {
    return _enqueue<ProfileModel?>(() async {
      String? userProfile = await _prefs.getString(_profileKey);
      if (userProfile == null || userProfile.isEmpty) return null;

      try {
        Map<String, dynamic> json = jsonDecode(userProfile);
        return ProfileModel.fromJson(json);
      } catch (_) {
        await _prefs.remove(_profileKey);
        return null;
      }
    });
   
  }

  static Future<void> deleteProfile()  {
    return _enqueue<void>(() async {
      await _prefs.remove(_profileKey);
    });
  }
}
