import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/data/task_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/task_provider.dart';
import 'package:test1/pages/add_task_page.dart';
import 'package:test1/pages/task_details_page.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:test1/providers/profile_provider.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/providers/avatar_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() {
    return HomePageState();
  }
}

class HomePageState extends ConsumerState<HomePage> {
  Widget emptySpace = SizedBox(height: 10);
  ProfileModel? get profile => ref.read(profileProvider).asData?.value;

  String get name => profile?.name ?? 'User';

  String get email => profile?.email ?? '';

  String? get avatarUrl => profile?.avatarUrl;

  int totalTasks(List<TaskData> tasks) => tasks.length;

  int completedTasks(List<TaskData> tasks) =>
      tasks.where((task) => task.isCompleted).length;

  int remainingTasks(List<TaskData> tasks) =>
      tasks.where((task) => !task.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final avatarAsync = ref.watch(avatarProvider);
    final profileAsync = ref.watch(profileProvider);


    final tasks = ref.watch(tasksProvider);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(13.0),
        child: Column(
          children: [
            _buildWelcomeSection(),
            emptySpace,
            _buildTaskStatistics(tasks),
            _buildRecentTasks(tasks),
          ],
        ),
      ),
    );
  }

  _buildWelcomeSection() {
    return Container(
      clipBehavior: Clip.antiAlias,
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: AssetImage("assets/image/welcome_section3.jpeg"),
          fit: BoxFit.fill,
        ),
      ),
      padding: EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.primary.withValues(alpha: 0.5), width: 5),
            ),
            child: ClipOval(
              child: ref
                  .watch(avatarProvider)
                  .when(
                    data: (file) => file != null
                        ? Image.file(file, fit: BoxFit.cover)
                        : Image.asset(
                            'assets/image/default_avatar.png',
                            fit: BoxFit.cover,
                          ),
                    loading: () => Image.asset(
                      'assets/image/default_avatar.png',
                      fit: BoxFit.cover,
                    ),
                    error: (_, _) => Image.asset(
                      'assets/image/default_avatar.png',
                      fit: BoxFit.cover,
                    ),
                  ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Welcome back,",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${(name[0].toUpperCase() + name.substring(1).split(' ')[0])}!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: context.colors.primary,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "Let's get thing done today ",
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Transform.rotate(
            angle: 0.2,
            child: Icon(
              Icons.assignment_turned_in_outlined,
              size: 80,
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  _buildTaskStatistics(List<TaskData> tasks) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: _buildStatisticCard(
              Icons.assignment_rounded,
              context.colors.primary,
              totalTasks(tasks),
              "Total Tasks",
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _buildStatisticCard(
              Icons.check_circle,
              Colors.green,
              completedTasks(tasks),
              "Completed",
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _buildStatisticCard(
              Icons.access_time_filled_rounded,
              Colors.red,
              remainingTasks(tasks),
              "Remaining",
            ),
          ),
        ],
      ),
    );
  }

  _buildStatisticCard(
    IconData icon,
    Color iconColor,
    int taskStatus,
    String taskType,
  ) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Color(0xFFEBE4FE),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 45),
          Text(
            "${taskStatus}",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text("${taskType}", style: TextStyle(fontSize: 15)),
        ],
      ),
    );
  }

  _buildRecentTasks(List<TaskData> tasks) {
    final recentTasks = tasks.length < 3
        ? tasks
        : tasks.sublist(tasks.length - 3);
    return Container(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent Tasks",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
              ),
              MaterialButton(
                onPressed: () {
                  context.go('/tasks');
                },
                child: Row(
                  children: [
                    Text(
                      "View All",
                      style: TextStyle(color: context.colors.primary),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.arrow_forward_ios_outlined, size: 15),
                  ],
                ),
              ),
            ],
          ),

          recentTasks.isEmpty
              ? ListView(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: [_buildEmptyTasks()],
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: recentTasks.length,
                  itemBuilder: (context, index) => _buildRecentTaskCard(
                    recentTasks[index],
                    tasks.indexOf(recentTasks[index]),
                  ),
                ),
        ],
      ),
    );
  }

  _buildRecentTaskCard(TaskData task, int taskIndex) {
    return Container(
      child: Row(
        children: [
          Transform.scale(
            scale: 1.3,
            child: Checkbox(
              value: task.isCompleted,
              onChanged: (value) {
                ref
                    .read(tasksProvider.notifier)
                    .toggleTaskCompletion(taskIndex);
              },
              shape: CircleBorder(),
            ),
          ),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ListTile(
                    title: Text(
                      "${task.title}",
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: task.isCompleted ? Colors.grey : Colors.black,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(Icons.date_range, color: Colors.grey, size: 15),
                        SizedBox(width: 5),
                        Text(
                          "${task.date.toString().split(" ")[0]}",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                MaterialButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TaskDetailsPage(task: task),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        "${task.priority.name[0].toUpperCase() + task.priority.name.substring(1)}",
                        style: TextStyle(
                          color: task.priority == Priority.low
                              ? Colors.green
                              : task.priority == Priority.medium
                              ? Colors.orange
                              : Colors.red,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(width: 30),
                      Icon(Icons.arrow_forward_ios_outlined, size: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _buildEmptyTasks() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Icon(
              Icons.assignment_outlined,
              color: context.colors.primary,
              size: 120,
            ),
          ),
          SizedBox(height: 10),
          Center(
            child: Text(
              "No tasks yet!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),

          Container(
            child: Center(
              child: Column(
                children: [
                  Text(
                    "Start by creating your first task",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  Center(child: _buildCreateTaskButton()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _buildCreateTaskButton() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.primary,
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
                Text("+", style: TextStyle(fontSize: 30, color: Colors.white)),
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
}
