import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvatarStorage {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const String _avatarMetadataKey = 'cached_avatar_metadata';

  static const String defaultAvatarAsset = 'assets/image/default_avatar.png';

  static Future<void> _pendingOperation = Future<void>.value();

  // Organize storage operations.
  static Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _pendingOperation.then((_) => operation());

    _pendingOperation = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return result;
  }

  // Get or create the avatar directory.
  static Future<Directory> _getAvatarDirectory() async {
    final appDirectory = await getApplicationSupportDirectory();

    final directory = Directory('${appDirectory.path}/avatars');

    await directory.create(recursive: true);

    return directory;
  }

  // Read cached image metadata.
  static Future<Map<String, dynamic>?> _getMetadata() async {
    final raw = await _prefs.getString(_avatarMetadataKey);

    if (raw == null || raw.isEmpty) return null;

    try {
      final data = jsonDecode(raw);

      if (data is! Map<String, dynamic>) return null;

      return data;
    } on FormatException {
      return null;
    }
  }

  // Get the cached file without entering the queue again.
  static Future<File?> _getCachedAvatar(String userId) async {
    final metadata = await _getMetadata();

    if (metadata == null || metadata['user_id'] != userId) {
      return null;
    }

    final path = metadata['path'];

    if (path is! String || path.isEmpty) return null;

    final directory = await _getAvatarDirectory();
    final file = File(path);

    if (file.parent.path != directory.path) return null;

    if (!await file.exists() || await file.length() <= 0) {
      return null;
    }

    return file;
  }

  // Public method for reading the cached avatar.
  static Future<File?> getCachedAvatar(String userId) {
    return _enqueue<File?>(() async {
      return _getCachedAvatar(userId);
    });
  }

  // Check whether the avatar is already cached.
  static Future<bool> isAvatarCached({
    required String userId,
    required String avatarUrl,
  }) {
    return _enqueue<bool>(() async {
      final file = await _getCachedAvatar(userId);
      final metadata = await _getMetadata();

      return file != null && metadata?['url'] == avatarUrl;
    });
  }

  // Delete an old image safely.
  static Future<void> _deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;

    final directory = await _getAvatarDirectory();
    final file = File(path);

    if (file.parent.path == directory.path && await file.exists()) {
      await file.delete();
    }
  }

  // Download and cache the avatar.
  static Future<File> downloadAvatar({
    required String userId,
    required String avatarUrl,
    required bool Function() isCurrentSession,
  }) {
    return _enqueue<File>(() async {
      if (!isCurrentSession()) {
        throw Exception('Session is no longer active');
      }

      final metadata = await _getMetadata();
      final cachedFile = await _getCachedAvatar(userId);

      // Avoid downloading the same image again.
      if (cachedFile != null && metadata?['url'] == avatarUrl) {
        if (!isCurrentSession()) {
          throw Exception('Session is no longer active');
        }

        return cachedFile;
      }

      final directory = await _getAvatarDirectory();

      final filePath =
          '${directory.path}/avatar_${DateTime.now().microsecondsSinceEpoch}.img';

      final newFile = File(filePath);

      try {
        if (!isCurrentSession()) {
          throw Exception('Session is no longer active');
        }

        await _dio.download(avatarUrl, filePath);

        if (!await newFile.exists() || await newFile.length() <= 0) {
          throw Exception('Avatar download failed');
        }

        if (!isCurrentSession()) {
          throw Exception('Session is no longer active');
        }

        // Save the new image metadata.
        await _prefs.setString(
          _avatarMetadataKey,
          jsonEncode({'user_id': userId, 'url': avatarUrl, 'path': filePath}),
        );
      } catch (_) {
        // Remove incomplete or unsuccessful downloads.
        try {
          await _deleteFile(filePath);
        } catch (_) {}

        rethrow;
      }

      // Delete the old image after saving the new one.
      final oldPath = metadata?['path'];

      if (oldPath is String && oldPath != filePath) {
        try {
          await _deleteFile(oldPath);
        } catch (_) {
          // Keep the new avatar if old file deletion fails.
        }
      }

      if (!isCurrentSession()) {
        throw Exception('Session is no longer active');
      }

      return newFile;
    });
  }

  // Delete all locally cached avatars.
  static Future<void> deleteAvatar() {
    return _enqueue<void>(() async {
      final directory = await _getAvatarDirectory();

      await _prefs.remove(_avatarMetadataKey);

      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
  }
}
