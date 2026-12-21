import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:test1/data/task_snapshot.dart';

// Account-scoped cache + outbox, in one JSON value. Keep unsynced changes when
// signing out so the same account can recover them on its next sign-in.
class TaskStorage {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static String _key(String userId) => 'tasks_v2_$userId';

  static Future<TaskSnapshot> load(String userId) async {
    final raw = await _prefs.getString(_key(userId));
    if (raw == null) return TaskSnapshot(ownerId: userId);

    // Do not silently erase a corrupt outbox: the UI can report the failure.
    return TaskSnapshot.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
      userId,
    );
  }

  static Future<void> save(TaskSnapshot snapshot) => _prefs.setString(
    _key(snapshot.ownerId),
    jsonEncode(snapshot.toJson()),
  );
}
