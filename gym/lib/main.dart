import 'package:flutter/material.dart';

import 'body_focus_page.dart';
import 'my_workout_page.dart';
import 'settings_page.dart';

void main() => runApp(const GymApp());

class GymApp extends StatefulWidget {
  const GymApp({super.key});

  @override
  State<GymApp> createState() => _GymAppState();
}

class _GymAppState extends State<GymApp> {
  final _bodyFocusNavigatorKey = GlobalKey<NavigatorState>();
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Workout',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1265E8)),
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
      ),
      home: Scaffold(
        body: IndexedStack(
          index: _selectedTab,
          children: [
            Navigator(
              key: _bodyFocusNavigatorKey,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const BodyFocusPage(),
              ),
            ),
            const MyWorkoutPage(),
            const SettingsPage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (index) => setState(() => _selectedTab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.accessibility_new_rounded),
              selectedIcon: Icon(Icons.accessibility_new_rounded),
              label: 'Body Focus',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center_rounded),
              label: 'My Workouts',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
