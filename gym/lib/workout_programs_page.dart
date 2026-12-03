
import 'package:flutter/material.dart';
import 'exercise_details_page.dart';
class WorkoutProgramsPage extends StatefulWidget {
  final String bodyPart;

  const WorkoutProgramsPage({
    super.key,
    required this.bodyPart,
  });

  @override
  State<WorkoutProgramsPage> createState() =>
      _WorkoutProgramsPageState();
}

class _WorkoutProgramsPageState
    extends State<WorkoutProgramsPage> {
  String selectedLevel = 'Beginner';

  final List<String> levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  final Map<String, List<Map<String, dynamic>>> workouts = {
    'Chest': [
      {
        'name': 'Bench Press',
        'description': 'Build chest strength',
        'sets': '3 Sets',
        'reps': '12 Reps',
        'time': '10 min',
        'icon': Icons.fitness_center,
      },
      {
        'name': 'Incline Dumbbell Press',
        'description': 'Upper chest workout',
        'sets': '3 Sets',
        'reps': '10 Reps',
        'time': '10 min',
        'icon': Icons.sports_gymnastics,
      },
      {
        'name': 'Chest Fly',
        'description': 'Train chest muscles',
        'sets': '3 Sets',
        'reps': '12 Reps',
        'time': '8 min',
        'icon': Icons.open_in_full,
      },
      {
        'name': 'Push Ups',
        'description': 'Improve chest strength',
        'sets': '3 Sets',
        'reps': '15 Reps',
        'time': '7 min',
        'icon': Icons.accessibility_new,
      },
      {
        'name': 'Chest Dips',
        'description': 'Chest and triceps workout',
        'sets': '3 Sets',
        'reps': '8 Reps',
        'time': '8 min',
        'icon': Icons.sports,
      },
    ],

    'Abs': [
      {
        'name': 'Crunches',
        'description': 'Train abdominal muscles',
        'sets': '3 Sets',
        'reps': '15 Reps',
        'time': '5 min',
        'icon': Icons.accessibility_new,
      },
      {
        'name': 'Plank',
        'description': 'Build core strength',
        'sets': '3 Sets',
        'reps': '30 sec',
        'time': '5 min',
        'icon': Icons.timer,
      },
      {
        'name': 'Leg Raises',
        'description': 'Lower abs workout',
        'sets': '3 Sets',
        'reps': '12 Reps',
        'time': '6 min',
        'icon': Icons.fitness_center,
      },
    ],

    'Arms': [
      {
        'name': 'Bicep Curl',
        'description': 'Build biceps strength',
        'sets': '3 Sets',
        'reps': '12 Reps',
        'time': '7 min',
        'icon': Icons.fitness_center,
      },
      {
        'name': 'Triceps Pushdown',
        'description': 'Train triceps muscles',
        'sets': '3 Sets',
        'reps': '12 Reps',
        'time': '7 min',
        'icon': Icons.sports_gymnastics,
      },
      {
        'name': 'Hammer Curl',
        'description': 'Arm strength exercise',
        'sets': '3 Sets',
        'reps': '10 Reps',
        'time': '6 min',
        'icon': Icons.sports,
      },
    ],
  };

  List<Map<String, dynamic>> get currentWorkouts {
    return workouts[widget.bodyPart] ??
        [
          {
            'name': '${widget.bodyPart} Workout',
            'description': 'Train your ${widget.bodyPart}',
            'sets': '3 Sets',
            'reps': '12 Reps',
            'time': '10 min',
            'icon': Icons.fitness_center,
          },
          {
            'name': 'Strength Training',
            'description': 'Build strength',
            'sets': '3 Sets',
            'reps': '10 Reps',
            'time': '8 min',
            'icon': Icons.sports_gymnastics,
          },
        ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${widget.bodyPart} Workout',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0755C9),
                    Color(0xFF258BFA),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BUILD YOUR STRENGTH',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.bodyPart} Training',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose your workout and get stronger!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Row(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Train • Improve • Repeat',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Level Selection
            const Text(
              'Choose Your Level',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            Row(
              children: levels.map((level) {
                final bool isSelected =
                    selectedLevel == level;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedLevel = level;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF1265E8)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF1265E8)
                                : const Color(0xFFE5EAF3),
                          ),
                        ),
                        child: Text(
                          level,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 25),

            // Workout List Title
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Exercises',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${currentWorkouts.length} Workouts',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Workout Cards
            ...currentWorkouts.map((workout) {
              return workoutCard(workout);
            }),
          ],
        ),
      ),
    );
  }

  Widget workoutCard(Map<String, dynamic> workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5EAF3),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ExerciseDetailsPage(
        exerciseName: workout['name'] as String,
        bodyPart: widget.bodyPart,
        sets: workout['sets'] as String,
        reps: workout['reps'] as String,
        duration: workout['time'] as String,
      ),
    ),
  );
},
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              // Exercise Image Placeholder
              Container(
                width: 90,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  workout['icon'] as IconData,
                  size: 43,
                  color: const Color(0xFF1265E8),
                ),
              ),

              const SizedBox(width: 13),

              // Exercise Information
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout['name'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      workout['description'] as String,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.fitness_center,
                          size: 14,
                          color: Color(0xFF1265E8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          workout['sets'] as String,
                          style: const TextStyle(fontSize: 11),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          workout['reps'] as String,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          workout['time'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 17,
                color: Color(0xFF1265E8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
