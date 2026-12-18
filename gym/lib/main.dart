import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'body_focus_page.dart';
import 'my_offers_page.dart';
import 'my_workout_page.dart';
import 'settings_page.dart';
import 'workout_plan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WorkoutPlan.instance.load();
  runApp(const GymApp());
}

class GymApp extends StatefulWidget {
  const GymApp({super.key});

  @override
  State<GymApp> createState() => _GymAppState();
}

class _GymAppState extends State<GymApp> {
  final _bodyFocusNavigatorKey = GlobalKey<NavigatorState>();
  final _settings = AppSettings();
  int _selectedTab = 0;

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSettingsScope(
    settings: _settings,
    child: AnimatedBuilder(
      animation: _settings,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: appWord(context, 'appTitle'),
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1265E8),
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1265E8),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF121212),
        ),
        themeMode: _settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: Directionality(
          textDirection: _settings.isKurdish
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Scaffold(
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
                const MyOffersPage(),
                const SettingsPage(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (index) =>
                  setState(() => _selectedTab = index),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.accessibility_new_rounded),
                  selectedIcon: const Icon(Icons.accessibility_new_rounded),
                  label: appWord(context, 'bodyFocus'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.fitness_center_outlined),
                  selectedIcon: const Icon(Icons.fitness_center_rounded),
                  label: appWord(context, 'myWorkouts'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.local_offer_outlined),
                  selectedIcon: const Icon(Icons.local_offer_rounded),
                  label: appWord(context, 'myOffers'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: appWord(context, 'settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
