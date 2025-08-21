import 'package:flutter/material.dart';
import 'todo_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TODO LIST',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TodoPage(baseUrl: "http://192.168.1.211:5000"),
    );
  }
}
