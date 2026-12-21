import 'package:dio/dio.dart';
import 'package:test1/core/network/dio_client.dart';
import 'package:test1/data/task_data.dart';

class TaskServices {
  final Dio _dio = DioClient.dio;
  static const String _endpoint = '/rest/v1/tasks';

  // Bind requests to the initiating session, including the first attempt.
  Options _options(String sessionId, {String? prefer}) => Options(
    extra: {'expected_session_id': sessionId},
    headers: {if (prefer != null) 'Prefer': prefer},
  );

  Future<List<TaskData>> getTasks({
    required String userId,
    required String sessionId,
  }) async {
    // Page through PostgREST's row limit.
    final tasks = <TaskData>[];
    const pageSize = 100;
    for (var offset = 0; ; offset += pageSize) {
      final response = await _dio.get<List<dynamic>>(
        _endpoint,
        queryParameters: {
          'select': '*',
          'user_id': 'eq.$userId',
          'order': 'created_at.desc,id.asc',
          'limit': pageSize,
          'offset': offset,
        },
        options: _options(sessionId),
      );
      final data = response.data;
      if (data == null) throw StateError('Failed to retrieve tasks');
      final page = data.map((json) => TaskData.fromJson(
        Map<String, dynamic>.from(json as Map),
      )).toList();
      if (page.any((task) => task.userId != userId)) {
        throw StateError('Unexpected task owner');
      }
      tasks.addAll(page);
      if (page.length < pageSize) break;
    }
    return tasks;
  }

  // An idempotent INSERT: retrying after a lost response uses the same UUID.
  Future<TaskData> addTask(TaskData task, {
    required String sessionId,
  }) async {
    final response = await _dio.post<List<dynamic>>(
      _endpoint,
      queryParameters: {'on_conflict': 'id'},
      data: task.toJson(),
      options: _options(
        sessionId,
        prefer: 'resolution=merge-duplicates,return=representation',
      ),
    );
    return _readTask(response.data, task);
  }

  Future<TaskData> updateTask(TaskData task, {
    required String sessionId,
  }) async {
    final response = await _dio.patch<List<dynamic>>(
      _endpoint,
      queryParameters: {'id': 'eq.${task.id}', 'user_id': 'eq.${task.userId}'},
      data: {
        'title': task.title,
        'description': task.description,
        'date': task.date.toIso8601String().split('T').first,
        'priority': task.priority.name,
        'is_completed': task.isCompleted,
      },
      options: _options(sessionId, prefer: 'return=representation'),
    );
    return _readTask(response.data, task);
  }

  Future<void> deleteTask(String taskId, {
    required String userId,
    required String sessionId,
  }) async {
    // Deleting an already-absent row is safe when retrying offline changes.
    await _dio.delete<void>(
      _endpoint,
      queryParameters: {'id': 'eq.$taskId', 'user_id': 'eq.$userId'},
      options: _options(sessionId, prefer: 'return=minimal'),
    );
  }

  TaskData _readTask(List<dynamic>? data, TaskData expected) {
    if (data == null || data.isEmpty) {
      throw StateError('Task not found or operation failed');
    }
    final task = TaskData.fromJson(Map<String, dynamic>.from(data.first as Map));
    if (task.id != expected.id || task.userId != expected.userId) {
      throw StateError('Unexpected task returned by server');
    }
    return task;
  }
}
