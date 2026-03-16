import 'package:flutter/material.dart';
import 'screens/welcome_page.dart';
import 'screens/search_group_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Caisse GUI",
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: WelcomePage(),
      routes: {
        '/search': (context) => SearchGroupPage(),
      },
    );
  }
}