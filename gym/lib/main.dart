import 'package:flutter/material.dart';
import 'body_focus_page.dart';

void main() {
  runApp(const GymApp());
}

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Workout',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1265E8),
      ),
      home: const BodyFocusPage(),
    );
  }
}