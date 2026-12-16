import 'package:flutter/material.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/pages/home_content.dart';
import 'package:test1/pages/profile_page.dart';
import 'package:test1/pages/tasks_page.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  List<TaskData> tasks = [];
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  int bottomNavigationIndex = 0;
  List<String> currentPageAppBar = ["Home", "Tasks", "Profile"];

  @override
  Widget build(BuildContext context) {
    List<Widget> currentPage = [HomeContent(tasks: tasks,onViewAll: goToTasks,), TasksPage(tasks: tasks,), ProfilePage()];
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: bottomNavigationIndex,
        onTap: (value) {
          setState(() {
            bottomNavigationIndex = value;
          });
        },
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.black,

        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_sharp),
            label: "Tasks",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      key: scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(
          currentPageAppBar[bottomNavigationIndex],
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: IndexedStack(
        index: bottomNavigationIndex,
        children: currentPage,
      ),
    );
  }
  void goToTasks() {
    setState(() {
      bottomNavigationIndex = 1;
    });
  }
}
