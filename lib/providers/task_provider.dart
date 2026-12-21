import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/core/network/api_error_handler.dart';
import 'package:test1/core/storage/secure_storage.dart';
import 'package:test1/core/storage/task_storage.dart';
import 'package:test1/core/utils/jwt_utils.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/data/task_snapshot.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/services/task_services.dart';
import 'package:uuid/uuid.dart';

class _TaskSession {
  final AuthNotifier auth;
  final int generation;
  final String userId;
  final String sessionId;
  final bool autoSync;
  bool active = true;
  late TaskSnapshot board;
  Future<bool>? syncFuture;

  _TaskSession({
    required this.auth,
    required this.generation,
    required this.userId,
    required this.sessionId,
    required this.autoSync,
  });

  bool get isCurrent =>
      active && !auth.isLoggingOut && auth.sessionGeneration == generation;

  void check() {
    if (!isCurrent) throw StateError('Session is no longer active');
  }
}

class TasksNotifier extends AsyncNotifier<TaskSnapshot> {
  final TaskServices _service = TaskServices();
  static Future<void> _pendingOperation = Future<void>.value();
  _TaskSession? _session;

  // Serialize local reads/writes, not network requests. This keeps the editor
  // responsive and prevents an older write from overwriting a newer one.
  static Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _pendingOperation.then((_) => operation());
    _pendingOperation = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return result;
  }

  @override
  Future<TaskSnapshot> build() async {
    final status = ref.watch(authProvider);
    final auth = ref.read(authProvider.notifier);
    final generation = auth.sessionGeneration;
    _session = null;
    var active = true;
    _TaskSession? session;
    ref.onDispose(() {
      active = false;
      session?.active = false;
    });

    if (status != AuthStatus.authenticated && status != AuthStatus.offline) {
      return TaskSnapshot(ownerId: '');
    }

    final token = await SecureStorage.getAccessToken();
    if (!active || auth.isLoggingOut || auth.sessionGeneration != generation) {
      throw StateError('Session is no longer active');
    }

    final userId = token == null ? null : JwtUtils.getUserId(token);
    final sessionId = token == null ? null : JwtUtils.getSessionId(token);
    if (userId == null || sessionId == null) {
      throw StateError('No active task session');
    }

    final current = _TaskSession(
      auth: auth,
      generation: generation,
      userId: userId,
      sessionId: sessionId,
      autoSync: status == AuthStatus.authenticated,
    );
    session = current;
    _session = current;

    current.board = await _enqueue(() async {
      current.check();
      return TaskStorage.load(userId);
    });
    current.check();

    if (current.autoSync) {
      // Let Riverpod publish the cached state before starting the sync.
      Future<void>.delayed(Duration.zero, () async {
        if (current.isCurrent && identical(_session, current)) {
          await syncTasks();
        }
      });
    }
    return current.board;
  }

  _TaskSession _requireSession() {
    final session = _session;
    if (session == null || state.asData == null) {
      throw StateError('Tasks are not ready yet');
    }
    session.check();
    return session;
  }

  // Used by the editor to create a task for the active account.
  String get currentUserId => _requireSession().userId;

  void _publish(_TaskSession session, TaskSnapshot snapshot) {
    session.check();
    if (!identical(_session, session)) {
      throw StateError('Session is no longer active');
    }
    session.board = snapshot;
    state = AsyncData(snapshot);
  }

  Future<void> _persist(_TaskSession session, TaskSnapshot snapshot) async {
    session.check();
    await TaskStorage.save(snapshot);
    _publish(session, snapshot);
  }

  void _autoSync(_TaskSession session) {
    if (session.isCurrent && session.autoSync && identical(_session, session)) {
      unawaited(syncTasks().then<void>((_) {}));
    }
  }

  Future<void> saveTask(TaskData task, {bool restore = false}) async {
    final session = _requireSession();
    if (task.userId != session.userId) {
      throw StateError('Task belongs to another account');
    }
    if (task.title.trim().isEmpty) throw StateError('Task title is required');

    await _enqueue(() async {
      session.check();
      final board = session.board;
      final exists = board.tasks.any((item) => item.id == task.id);
      final previous = board.pending[task.id];
      final kind = restore || !exists || previous?.kind == TaskChangeKind.create
          ? TaskChangeKind.create
          : TaskChangeKind.update;

      await _persist(session, board.copyWith(
        tasks: [task, ...board.tasks.where((item) => item.id != task.id)],
        pending: {
          ...board.pending,
          task.id: TaskChange(kind, const Uuid().v4()),
        },
      ));
    });
    _autoSync(session);
  }

  Future<void> addTask(TaskData task) => saveTask(task);
  Future<void> updateTask(TaskData task) => saveTask(task);
  Future<void> restoreTask(TaskData task) => saveTask(task, restore: true);

  Future<void> deleteTask(String taskId) async {
    final session = _requireSession();
    await _enqueue(() async {
      session.check();
      final board = session.board;
      if (!board.tasks.any((task) => task.id == taskId)) return;

      // Even a pending create may already have reached the server. Keep a
      // deletion tombstone until the server acknowledges it.
      await _persist(session, board.copyWith(
        tasks: board.tasks.where((task) => task.id != taskId).toList(),
        pending: {
          ...board.pending,
          taskId: TaskChange(TaskChangeKind.delete, const Uuid().v4()),
        },
      ));
    });
    _autoSync(session);
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final session = _requireSession();
    await _enqueue(() async {
      session.check();
      final board = session.board;
      final task = board.tasks.firstWhere((item) => item.id == taskId);
      final updated = task.copyWith(isCompleted: !task.isCompleted);
      final kind = board.pending[taskId]?.kind == TaskChangeKind.create
          ? TaskChangeKind.create
          : TaskChangeKind.update;

      await _persist(session, board.copyWith(
        tasks: [for (final item in board.tasks)
          if (item.id == taskId) updated else item],
        pending: {
          ...board.pending,
          taskId: TaskChange(kind, const Uuid().v4()),
        },
      ));
    });
    _autoSync(session);
  }

  Future<bool> syncTasks() async {
    final session = _session;
    if (session == null || !session.isCurrent || state.asData == null) {
      return false;
    }
    if (session.syncFuture != null) return await session.syncFuture!;

    final operation = _sync(session);
    session.syncFuture = operation;
    var succeeded = false;
    try {
      succeeded = await operation;
      return succeeded;
    } finally {
      session.syncFuture = null;
      // A local edit may have arrived while the final server list was fetched.
      if (succeeded && session.isCurrent && session.board.pending.isNotEmpty) {
        Future<void>.delayed(Duration.zero, () async {
          if (session.isCurrent && identical(_session, session)) {
            await syncTasks();
          }
        });
      }
    }
  }

  Future<bool> _sync(_TaskSession session) async {
    try {
      await _enqueue(() async {
        session.check();
        _publish(session, session.board.copyWith(syncing: true, clearError: true));
      });

      // Upload one immutable revision at a time. Other saves can continue
      // while the request is running.
      while (session.board.pending.isNotEmpty) {
        session.check();
        final entry = session.board.pending.entries.first;
        final id = entry.key;
        final change = entry.value;

        TaskData? result;
        if (change.kind == TaskChangeKind.delete) {
          await _service.deleteTask(
            id, userId: session.userId, sessionId: session.sessionId,
          );
        } else {
          final task = session.board.tasks.firstWhere((item) => item.id == id);
          result = change.kind == TaskChangeKind.create
              ? await _service.addTask(task, sessionId: session.sessionId)
              : await _service.updateTask(task, sessionId: session.sessionId);
        }

        await _enqueue(() async {
          session.check();
          final board = session.board;
          // Never acknowledge an edit that arrived after this request started.
          if (board.pending[id]?.revision != change.revision) return;
          final remaining = {...board.pending}..remove(id);
          final tasks = result == null
              ? board.tasks
              : [for (final item in board.tasks)
                   if (item.id == id) result else item];
          await _persist(session, board.copyWith(tasks: tasks, pending: remaining));
        });
      }

      session.check();
      final remote = await _service.getTasks(
        userId: session.userId, sessionId: session.sessionId,
      );

      await _enqueue(() async {
        session.check();
        final board = session.board;
        // Edits made while fetching the server list take precedence locally.
        final merged = <String, TaskData>{for (final task in remote) task.id: task};
        for (final entry in board.pending.entries) {
          if (entry.value.kind == TaskChangeKind.delete) {
            merged.remove(entry.key);
          } else {
            merged[entry.key] = board.tasks.firstWhere((task) => task.id == entry.key);
          }
        }
        await _persist(session, board.copyWith(
          tasks: merged.values.toList(),
          hasSynced: true,
          syncing: false,
          clearError: true,
        ));
      });
      return true;
    } catch (error) {
      if (session.isCurrent && identical(_session, session)) {
        await _enqueue(() async {
          if (!session.isCurrent || !identical(_session, session)) return;
          final message = error is DioException
              ? ApiErrorHandler.handle(error)
              : 'Unable to sync tasks. Local changes are kept.';
          _publish(session, session.board.copyWith(syncing: false, syncError: message));
        });
      }
      return false;
    }
  }

  Future<void> refreshTasks() async {
    await syncTasks();
  }
}

final tasksProvider = AsyncNotifierProvider<TasksNotifier, TaskSnapshot>(
  TasksNotifier.new,
);
