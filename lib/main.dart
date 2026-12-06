import 'package:flutter/material.dart';
import 'package:test1/authentication/login_page.dart';
// import 'package:test1/home/home_page.dart';
import 'package:test1/authentication/register_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int selectedIndex = 0;

  List images = ["assets/image/cat1.png", "assets/image/cat2.png"];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: "Alexandria"
      ),
      home: LoginPage() ,
      // routes: {
      //   "home" : (context) => HomePage(),
      //   "aboutUs" : (context) => AboutUs(),
      // },
    );
  }
}
