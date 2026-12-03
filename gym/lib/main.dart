
import 'package:flutter/material.dart';
import 'workout_programs_page.dart';
void main() {
  runApp(const GymWorkoutApp());
}

class GymWorkoutApp extends StatelessWidget {
  const GymWorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Workout',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1265E8),
        ),
      ),
      home: const BodyFocusPage(),
    );
  }
}

class BodyFocusPage extends StatelessWidget {
  const BodyFocusPage({super.key});

  final List<Map<String, dynamic>> bodyParts = const [
    {'name': 'Abs', 'icon': Icons.accessibility_new},
    {'name': 'Chest', 'icon': Icons.fitness_center},
    {'name': 'Arms', 'icon': Icons.sports_gymnastics},
    {'name': 'Forearms', 'icon': Icons.back_hand},
    {'name': 'Shoulders', 'icon': Icons.accessibility},
    {'name': 'Back', 'icon': Icons.airline_seat_flat},
    {'name': 'Legs', 'icon': Icons.directions_walk},
    {'name': 'Full Body', 'icon': Icons.sports_martial_arts},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gym Workout',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Get Fit, Be Stronger',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Hero Banner
              Container(
                height: 175,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0755C9),
                      Color(0xFF258BFA),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 20,
                      top: 30,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Start Your\nFitness Journey',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Choose a focus area below',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      right: 15,
                      bottom: 15,
                      child: Icon(
                        Icons.fitness_center,
                        color: Colors.white70,
                        size: 90,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Body Focus Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Body Focus',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Body Parts Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: bodyParts.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final part = bodyParts[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                   onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => WorkoutProgramsPage(
        bodyPart: part['name'] as String,
      ),
    ),
  );
},
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFE5EAF3),
                        ),
                        boxShadow: [
                          BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            part['icon'] as IconData,
                            size: 43,
                            color: const Color(0xFF1265E8),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            part['name'] as String,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

    );
  }
}
