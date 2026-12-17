import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/data/task_data.dart';

class TasksNotifier extends Notifier<List<TaskData>> {
  @override
  List<TaskData> build() {
    return [];
  }

  void addTask(TaskData task) {
    state = [...state, task];
  }

  void updateTask(int index, TaskData updatedTask) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updatedTask else state[i],
    ];
  }

  void deleteTask(int index) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
  }

  void toggleTaskCompletion(int index) {
    final task = state[index];

    final updatedTask = TaskData(
      title: task.title,
      description: task.description,
      date: task.date,
      priority: task.priority,
      isCompleted: !task.isCompleted
    );
    updateTask(index, updatedTask);
  }

  void restoreTask(int index, TaskData task) {
    final updatedTasks = [...state];
    updatedTasks.insert(index, task);
    state = updatedTasks;
  }
}

final tasksProvider = NotifierProvider<TasksNotifier, List<TaskData>>(
  TasksNotifier.new,
);
