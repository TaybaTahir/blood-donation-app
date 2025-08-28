import 'package:flutter/material.dart';
import 'login.dart';

void main() {
  runApp(const MyApp());
}
const String baseURL = "http://10.0.2.2:8000/api";

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blood Donation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const LoginPage(),
    );
  }
}
