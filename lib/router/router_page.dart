import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RouterPage extends StatelessWidget {
  static const List<String> pageTitles = [
    'Home',
    'Tasks',
    'Profile',
  ];
  final StatefulNavigationShell navigationShell;
  const RouterPage({super.key, required this.navigationShell});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pageTitles[navigationShell.currentIndex])),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,

        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home) , label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt) , label: "Tasks"),
          BottomNavigationBarItem(icon: Icon(Icons.person) , label: "Profile"),
        ],
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(index , initialLocation: index == navigationShell.currentIndex);
        },
      ),
      body: navigationShell,
    );
  }
}
