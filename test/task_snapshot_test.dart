import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/data/task_snapshot.dart';

TaskData task(String id, {String owner = 'user-a', int day = 22}) => TaskData(
  id: id,
  userId: owner,
  createdAt: DateTime.utc(2026, 12, day, 8),
  title: 'Study',
  description: 'Review notes',
  date: DateTime(2026, 12, day),
  priority: Priority.high,
);

void main() {
  test('Task JSON parses both date types and preserves values', () {
    final original = task('one').copyWith(isCompleted: true);
    final result = TaskData.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );
    expect(result.id, original.id);
    expect(result.userId, original.userId);
    expect(result.date, DateTime(2026, 12, 22));
    expect(result.createdAt, original.createdAt);
    expect(result.priority, Priority.high);
    expect(result.isCompleted, true);
    expect(result.description, 'Review notes');
  });

  test('copyWith can explicitly clear a description', () {
    final original = task('one');
    expect(original.copyWith(isCompleted: true).description, 'Review notes');
    expect(original.copyWith(clearDescription: true).description, isNull);
  });

  test('offline cache persists edits and deletion tombstones', () {
    final board = TaskSnapshot(
      ownerId: 'user-a',
      tasks: [task('older', day: 20), task('newer')],
      pending: const {
        'newer': TaskChange(TaskChangeKind.create, 'revision-one'),
        'deleted': TaskChange(TaskChangeKind.delete, 'revision-two'),
      },
      hasSynced: true,
      syncing: true,
      syncError: 'offline',
    );
    final loaded = TaskSnapshot.fromJson(
      jsonDecode(jsonEncode(board.toJson())) as Map<String, dynamic>,
      'user-a',
    );
    expect(loaded.tasks.map((item) => item.id), ['newer', 'older']);
    expect(loaded.pending['deleted']?.kind, TaskChangeKind.delete);
    expect(loaded.pending['newer']?.revision, 'revision-one');
    expect(loaded.hasSynced, true);
    expect(loaded.syncing, false);
    expect(loaded.syncError, isNull);
  });

  test('another account cannot load cached tasks', () {
    final board = TaskSnapshot(ownerId: 'user-a', tasks: [task('one')]);
    expect(() => TaskSnapshot.fromJson(board.toJson(), 'user-b'),
        throwsStateError);
  });

  test('reject a cached row belonging to another account', () {
    final board = TaskSnapshot(ownerId: 'user-a',
      tasks: [task('one', owner: 'user-b')]);
    expect(() => TaskSnapshot.fromJson(board.toJson(), 'user-a'),
        throwsStateError);
  });
}
