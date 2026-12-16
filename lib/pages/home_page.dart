import 'package:flutter/material.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/data/user_data.dart';
import 'package:test1/pages/add_task_page.dart';
import 'package:test1/pages/task_details_page.dart';

class HomeContent extends StatefulWidget {
  final List<TaskData> tasks;
  final VoidCallback onViewAll;

  HomeContent({super.key, required this.tasks, required this.onViewAll});

  @override
  State<HomeContent> createState() {
    return HomeContentState();
  }
}

class HomeContentState extends State<HomeContent> {
  Widget emptySpace = SizedBox(height: 10);

  List<TaskData> get tasks => widget.tasks;

  int get totalTasks => tasks.length;

  int get completedTasks =>
      tasks.where((task) => task.isCompleted == true).length;

  int get remainingTasks =>
      tasks.where((task) => task.isCompleted == false).length;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(13.0),
        child: Column(
          children: [
            _buildWelcomeSection(),
            emptySpace,
            _buildTaskStatistics(),
            _buildRecentTasks(),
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
              border: Border.all(color: Colors.blue, width: 3),
            ),
            child: ClipOval(
              child: Image.asset("assets/image/cat2.png", fit: BoxFit.cover),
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
                  "${(UserData.username![0].toUpperCase() + UserData.username!.substring(1))}!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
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
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  _buildTaskStatistics() {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: _buildStatisticCard(
              Icons.assignment_rounded,
              Colors.blue,
              totalTasks,
              "Total Tasks",
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _buildStatisticCard(
              Icons.check_circle,
              Colors.green,
              completedTasks,
              "Completed",
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _buildStatisticCard(
              Icons.access_time_filled_rounded,
              Colors.red,
              remainingTasks,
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

  _buildRecentTasks() {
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
                  widget.onViewAll();
                },
                child: Row(
                  children: [
                    Text("View All", style: TextStyle(color: Colors.blue)),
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
              children: [_buildEmptyTasks()])
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: recentTasks.length,
                  itemBuilder: (context, index) =>
                      _buildRecentTaskCard(recentTasks[index]),
                ),
        ],
      ),
    );
  }

  _buildRecentTaskCard(TaskData task) {
    return Container(
      child: Row(
        children: [
          Transform.scale(
            scale: 1.3,
            child: Checkbox(
              value: task.isCompleted,
              onChanged: (value) {
                setState(() {
                  task.isCompleted = value!;
                });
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
                    setState(() {});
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
              color: Colors.blue,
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
      setState(() {
        tasks.add(newTask);
      });
    }
  }
}
