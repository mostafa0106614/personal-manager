import 'package:flutter/material.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/authentication/register_page.dart';
import 'package:test1/theme/app_theme.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
   MyApp({super.key});
  List images = ["assets/image/cat1.png", "assets/image/cat2.png"];
  int selectedIndex = 0;





  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: LoginPage() ,
      // routes: {
      //   "router" : (context) => HomePage(),
      //   "aboutUs" : (context) => AboutUs(),
      // },
    );
  }
}
