import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'workout_plan.dart';
import 'workout_programs_page.dart';

class BodyFocusPage extends StatefulWidget {
  const BodyFocusPage({super.key});

  @override
  State<BodyFocusPage> createState() => _BodyFocusPageState();
}

class _BodyFocusPageState extends State<BodyFocusPage> {
  late Future<List<Map<String, dynamic>>> bodyPartsFuture;

  @override
  void initState() {
    super.initState();

    // Read body parts from SQLite
    bodyPartsFuture = DatabaseHelper.instance.getBodyParts();
  }

  // Return an icon according to body part name
  IconData getBodyPartIcon(String name) {
    switch (name) {
      case 'Abs':
        return Icons.accessibility_new;

      case 'Chest':
        return Icons.fitness_center;

      case 'Arms':
        return Icons.sports_gymnastics;

      case 'Forearms':
        return Icons.front_hand;

      case 'Shoulders':
        return Icons.accessibility;

      case 'Back':
        return Icons.airline_seat_recline_normal;

      case 'Legs':
        return Icons.directions_walk;

      case 'Full Body':
        return Icons.accessibility_new;

      default:
        return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        title: const Text(
          'Body Focus',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: const [WorkoutBasketButton(), SizedBox(width: 10)],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0755C9), Color(0xFF258BFA)],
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
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Select Body Part',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // Read body parts from SQLite
            FutureBuilder<List<Map<String, dynamic>>>(
              future: bodyPartsFuture,

              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                // No data
                final bodyParts = snapshot.data ?? [];

                if (bodyParts.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('No body parts found in database.'),
                    ),
                  );
                }

                // Display body parts
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: bodyParts.length,

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                    childAspectRatio: 1.35,
                  ),

                  itemBuilder: (context, index) {
                    final part = bodyParts[index];

                    final String name = part['name'] as String;

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                WorkoutProgramsPage(bodyPart: name),
                          ),
                        );
                      },

                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE5EAF3)),
                        ),

                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              part['image'] as String? ?? '',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  ColoredBox(
                                    color: const Color(0xFFE8F1FF),
                                    child: Icon(
                                      getBodyPartIcon(name),
                                      size: 35,
                                      color: const Color(0xFF1265E8),
                                    ),
                                  ),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Color(0xB0000000),
                                  ],
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
