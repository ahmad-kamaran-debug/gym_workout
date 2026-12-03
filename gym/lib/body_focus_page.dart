
import 'package:flutter/material.dart';
import 'workout_plan.dart';
import 'workout_programs_page.dart';

class BodyFocusPage extends StatelessWidget {
  const BodyFocusPage({super.key});

  final List<Map<String, dynamic>> bodyParts = const [
    {'name': 'Abs', 'icon': Icons.accessibility_new},
    {'name': 'Chest', 'icon': Icons.fitness_center},
    {'name': 'Arms', 'icon': Icons.sports_gymnastics},
    {'name': 'Forearms', 'icon': Icons.front_hand},
    {'name': 'Shoulders', 'icon': Icons.accessibility},
    {'name': 'Back', 'icon': Icons.airline_seat_recline_normal},
    {'name': 'Legs', 'icon': Icons.directions_walk},
    {'name': 'Full Body', 'icon': Icons.accessibility_new},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        title: const Text(
          'Body Focus',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          WorkoutBasketButton(),
          SizedBox(width: 10),
        ],
   

      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0755C9),
                    Color(0xFF258BFA),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BUILD YOUR BODY',
                    style: TextStyle(
                      color: Colors.white70,
                      letterSpacing: 1.2,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Choose Your Body Focus',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Select a muscle group to see exercises.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Select Body Part',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bodyParts.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 13,
                mainAxisSpacing: 13,
                childAspectRatio: 1.35,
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
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFE5EAF3),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          part['icon'] as IconData,
                          size: 35,
                          color: const Color(0xFF1265E8),
                        ),
                        const SizedBox(height: 10),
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
          ],
        ),
      ),
    );
  }
}
