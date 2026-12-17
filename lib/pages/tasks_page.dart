import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/task_provider.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/pages/add_task_page.dart';
import 'package:test1/widgets/task_card.dart';

enum TaskFilter { all, active, completed }

class TasksPage extends ConsumerStatefulWidget {

  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() {
    return TasksPageState();
  }
}

class TasksPageState extends ConsumerState<TasksPage> {
  TaskFilter selectedFilter = TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    Widget emptyState = _buildEmptyState("No tasks yet!", showButton: true);
    Widget emptyActiveTaskState = _buildEmptyState(
      "No active tasks!",
      showButton: false,
    );
    Widget emptyCompletedTaskState = _buildEmptyState(
      "No completed tasks!",
      showButton: false,
    );
    List<TaskData> filteredTasks = _getFilteredTasks(tasks);
    Widget taskList = _buildTaskList(filteredTasks , tasks);
    Widget content;

    if (tasks.isEmpty) {
      content = emptyState;
    } else if (filteredTasks.isEmpty) {
      if (selectedFilter == TaskFilter.active) {
        content = emptyActiveTaskState;
      } else if (selectedFilter == TaskFilter.completed) {
        content = emptyCompletedTaskState;
      } else {
        content = taskList;
      }
    } else {
      content = taskList;
    }

    return Column(
      children: [
        _buildFilterBar(),
        Expanded(child: content),
      ],
    );
  }

  _buildEmptyState(String text, {required bool showButton}) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Icon(
                Icons.assignment_outlined,
                color: Colors.blue,
                size: 150,
              ),
            ),
            SizedBox(height: 10),
            Center(
              child: Text(
                text,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
            ),
            if (showButton)
              Container(
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        "Top to create new task",
                        style: TextStyle(fontSize: 17 , color: Colors.grey),
                      ),
                      Center(child: _buildCreateTaskButton()),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  _buildTaskList(List<TaskData> filteredTasks , List<TaskData> tasks ) {
    return Container(
      child: Stack(
        children: [
          ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 10.0 , left: 10 , bottom: 5),
                child: TaskCard(
                  task: filteredTasks[index],
                  onDelete: () {
                    final deletedTask = filteredTasks[index];
                    final indexTasks = tasks.indexOf(deletedTask);
                    ref.read(tasksProvider.notifier).deleteTask(indexTasks);

                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          duration: Duration(seconds: 4),
                          content: Text("Task deleted"),
                          persist: false,
                          action: SnackBarAction(
                            textColor: Colors.blue,
                            label: "Undo",
                            onPressed: () {
                              ref.read(tasksProvider.notifier).restoreTask(indexTasks, deletedTask);
                            },
                          ),
                        ),
                      );
                  },
                ),
              );
            },
          ),
          Positioned(bottom: 20, right: 5, child: _buildAddTaskButton()),
        ],
      ),
    );
  }

  _buildAddTaskButton() {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadiusGeometry.circular(40),
          ),
          child: IconButton(
            onPressed: _addTask,
            icon: Icon(Icons.add, size: 40, color: Colors.white),
          ),
        ),
      ),
    );
  }

  _buildCreateTaskButton() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadiusGeometry.circular(30),
        ),
        child: MaterialButton(
          padding: EdgeInsets.symmetric(horizontal: 40),
          height: 50,

          onPressed: _addTask,
          child: IntrinsicWidth(
            child: Row(

              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                    "+",
                    style: TextStyle(fontSize: 30,
                      color: Colors.white,
                    )
                ),
                SizedBox(width: 10),
                Text(
                  "Create Task",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addTask() async {
    final newTask = await Navigator.push<TaskData>(
      context,
      MaterialPageRoute(builder: (context) => AddTaskPage()),
    );

    if (newTask != null) {
      ref.read(tasksProvider.notifier).addTask(newTask);
    }
  }

  _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ChoiceChip(
            padding: EdgeInsets.symmetric(horizontal: 10),
            selectedColor: Colors.blue,
            side: BorderSide.none,
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selectedFilter == TaskFilter.all
                  ? Colors.white
                  : Colors.blue,
            ),
            label: Text("All"),
            selected: selectedFilter == TaskFilter.all,
            onSelected: (value) {
              setState(() {
                selectedFilter = TaskFilter.all;
              });
            },
          ),
          SizedBox(width: 10,),
          ChoiceChip(
            padding: EdgeInsets.symmetric(horizontal: 10),
            selectedColor: Colors.blue,
            side: BorderSide.none,
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selectedFilter == TaskFilter.active
                  ? Colors.white
                  : Colors.blue,
            ),
            label: Text("Active"),
            selected: selectedFilter == TaskFilter.active,
            onSelected: (value) {
              setState(() {
                selectedFilter = TaskFilter.active;
              });
            },
          ),
          SizedBox(width: 10,),
          ChoiceChip(
            padding: EdgeInsets.symmetric(horizontal: 10),
            selectedColor: Colors.blue,

            side: BorderSide.none,
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selectedFilter == TaskFilter.completed
                  ? Colors.white
                  : Colors.blue,
            ),
            label: Text("Completed"),
            selected: selectedFilter == TaskFilter.completed,
            onSelected: (value) {
              setState(() {
                selectedFilter = TaskFilter.completed;
              });
            },
          ),
        ],
      ),
    );
  }

  _getFilteredTasks(List<TaskData> tasks) {
    switch (selectedFilter) {
      case TaskFilter.all:
        return tasks;
      case TaskFilter.completed:
        return tasks.where((task) => task.isCompleted == true).toList();

      case TaskFilter.active:
        return tasks.where((task) => !task.isCompleted).toList();
    }
  }
}
