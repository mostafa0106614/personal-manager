
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/core/storage/avatar_storage.dart';
import 'package:test1/providers/profile_provider.dart';
import 'package:test1/providers/auth_provider.dart';

final avatarProvider = FutureProvider<File?>((ref) async {
  final authStatus = ref.watch(authProvider);
  final authNotifier = ref.read(authProvider.notifier);
  final generation = authNotifier.sessionGeneration;

  bool isCurrentSession() {
    return !authNotifier.isLoggingOut &&
        authNotifier.sessionGeneration == generation;
  }

  if ((authStatus != AuthStatus.authenticated &&
      authStatus != AuthStatus.offline) ||
      !isCurrentSession()) {
    return null;
  }

  final profile = await ref.watch(profileProvider.future);

  if (!isCurrentSession()) return null;

  final avatarUrl = profile.avatarUrl;

  if (avatarUrl == null ||
      avatarUrl.isEmpty ||
      avatarUrl.endsWith('/avatars/default_avatar.png')) {
    return null;
  }

  try {
    final file = await AvatarStorage.downloadAvatar(
      userId: profile.id,
      avatarUrl: avatarUrl,
      isCurrentSession: isCurrentSession,
    );

    return isCurrentSession() ? file : null;
  } catch (_) {
    if (!isCurrentSession()) return null;

    final cachedFile =
    await AvatarStorage.getCachedAvatar(profile.id);

    return isCurrentSession() ? cachedFile : null;
  }
});