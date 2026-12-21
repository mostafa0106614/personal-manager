import 'package:test1/data/task_data.dart';

enum TaskChangeKind { create, update, delete }

// Each revision identifies one local change, even if the same task is edited
// again while an older revision is being uploaded.
class TaskChange {
  final TaskChangeKind kind;
  final String revision;

  const TaskChange(this.kind, this.revision);

  factory TaskChange.fromJson(Map<String, dynamic> json) => TaskChange(
    TaskChangeKind.values.byName(json['kind'] as String),
    json['revision'] as String,
  );

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'revision': revision,
  };
}

class TaskSnapshot {
  final String ownerId;
  final List<TaskData> tasks;
  final Map<String, TaskChange> pending;
  final bool hasSynced;

  // UI-only state: never persisted.
  final bool syncing;
  final String? syncError;

  TaskSnapshot({
    required this.ownerId,
    List<TaskData> tasks = const [],
    Map<String, TaskChange> pending = const {},
    this.hasSynced = false,
    this.syncing = false,
    this.syncError,
  }) : tasks = List.unmodifiable(
         [...tasks]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
       ),
       pending = Map.unmodifiable(pending);

  factory TaskSnapshot.fromJson(Map<String, dynamic> json, String userId) {
    if (json['owner_id'] != userId) {
      throw StateError('Cached tasks belong to another account');
    }
    final tasks = (json['tasks'] as List)
        .map((item) => TaskData.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    if (tasks.any((task) => task.userId != userId)) {
      throw StateError('Invalid cached task owner');
    }
    final pending = (json['pending'] as Map<String, dynamic>).map(
      (id, value) => MapEntry(
        id,
        TaskChange.fromJson(Map<String, dynamic>.from(value as Map)),
      ),
    );
    if (pending.entries.any((change) =>
        change.value.kind != TaskChangeKind.delete &&
        !tasks.any((task) => task.id == change.key))) {
      throw StateError('Invalid pending task change');
    }
    return TaskSnapshot(
      ownerId: userId,
      tasks: tasks,
      pending: pending,
      hasSynced: json['has_synced'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'owner_id': ownerId,
    'tasks': tasks.map((task) => task.toJson()).toList(),
    'pending': pending.map((id, change) => MapEntry(id, change.toJson())),
    'has_synced': hasSynced,
  };

  TaskSnapshot copyWith({
    List<TaskData>? tasks,
    Map<String, TaskChange>? pending,
    bool? hasSynced,
    bool? syncing,
    String? syncError,
    bool clearError = false,
  }) => TaskSnapshot(
    ownerId: ownerId,
    tasks: tasks ?? this.tasks,
    pending: pending ?? this.pending,
    hasSynced: hasSynced ?? this.hasSynced,
    syncing: syncing ?? this.syncing,
    syncError: clearError ? null : syncError ?? this.syncError,
  );
}
