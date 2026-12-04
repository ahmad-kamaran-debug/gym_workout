import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/workout_exercise.dart';
import 'exercise_details_page.dart';
import 'workout_plan.dart';

class WorkoutProgramsPage extends StatefulWidget {
  final String bodyPart;

  const WorkoutProgramsPage({super.key, required this.bodyPart});

  @override
  State<WorkoutProgramsPage> createState() => _WorkoutProgramsPageState();
}

class _WorkoutProgramsPageState extends State<WorkoutProgramsPage> {
  // Exercises from SQLite
  List<Map<String, dynamic>> exercises = [];

  // Selected levels for each exercise
  final Map<int, String> selectedLevels = {};

  // Loading state
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadExercises();
  }

  // 1. Load Exercises
  Future<void> loadExercises() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.instance.getExercisesByBodyPart(
        widget.bodyPart,
      );

      if (!mounted) return;

      setState(() {
        exercises = data;

        // Set default level for each exercise
        for (final exercise in exercises) {
          final id = exercise['id'] as int;

          selectedLevels.putIfAbsent(id, () => 'Beginner');
        }

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading exercises: $e')));
    }
  }

  // 2. Get Level Data
  Future<Map<String, dynamic>?> getLevelData(
    int exerciseId,
    String level,
  ) async {
    return await DatabaseHelper.instance.getExerciseLevel(exerciseId, level);
  }

  // 3. Change Exercise Level
  Future<void> changeLevel(int exerciseId, String level) async {
    setState(() {
      selectedLevels[exerciseId] = level;
    });
  }

  // 4. Add or remove an exercise from the workout plan
  Future<void> toggleExercise(
    Map<String, dynamic> exercise,
    String level,
  ) async {
    try {
      final exerciseId = exercise['id'] as int;
      final levelData = await getLevelData(exerciseId, level);
      if (levelData == null) return;

      final workoutExercise = _toWorkoutExercise(exercise, levelData);
      final isAdded = WorkoutPlan.instance.contains(workoutExercise);

      if (isAdded) {
        await WorkoutPlan.instance.remove(workoutExercise);
      } else {
        await WorkoutPlan.instance.add(workoutExercise);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdded
                ? 'Exercise removed from Workout Plan'
                : 'Exercise added to Workout Plan',
          ),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error adding exercise: $e')));
    }
  }

  // 5. Open Exercise Details
  void openExerciseDetails(
    Map<String, dynamic> exercise,
    Map<String, dynamic> levelData,
  ) {
    final workoutExercise = _toWorkoutExercise(exercise, levelData);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ExerciseDetailsPage(exercise: workoutExercise);
        },
      ),
    );
  }

  WorkoutExercise _toWorkoutExercise(
    Map<String, dynamic> exercise,
    Map<String, dynamic> levelData,
  ) {
    return WorkoutExercise(
      id: exercise['id'] as int,
      name: exercise['name'] as String,
      description: exercise['description'] as String? ?? '',
      sets: levelData['sets'] as int,
      reps: levelData['reps'] as int,
      duration: exercise['duration'] as int? ?? 0,
      iconCodePoint:
          exercise['icon_code_point'] as int? ?? Icons.fitness_center.codePoint,
      iconFontFamily:
          exercise['icon_font_family'] as String? ?? 'MaterialIcons',
      iconFontPackage: exercise['icon_font_package'] as String?,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: Colors.black,
        title: Text(
          '${widget.bodyPart} Workout',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : exercises.isEmpty
          ? const Center(
              child: Text(
                'No exercises found',
                style: TextStyle(color: Colors.black87, fontSize: 16),
              ),
            )
          : AnimatedBuilder(
              animation: WorkoutPlan.instance,
              builder: (context, child) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];

                  final exerciseId = exercise['id'] as int;

                  final selectedLevel =
                      selectedLevels[exerciseId] ?? 'Beginner';
                  final isAdded = WorkoutPlan.instance.exercises.any(
                    (item) => item.id == exerciseId,
                  );

                  return ExerciseCard(
                    exercise: exercise,
                    selectedLevel: selectedLevel,
                    isAdded: isAdded,

                    onLevelChanged: (level) {
                      changeLevel(exerciseId, level);
                    },

                    onToggle: () async {
                      await toggleExercise(exercise, selectedLevel);
                    },

                    onDetails: (levelData) {
                      openExerciseDetails(exercise, levelData);
                    },

                    getLevelData: (level) {
                      return getLevelData(exerciseId, level);
                    },
                  );
                },
              ),
            ),
    );
  }
}

// Exercise Card Widget
class ExerciseCard extends StatelessWidget {
  final Map<String, dynamic> exercise;

  final String selectedLevel;

  final bool isAdded;

  final Function(String) onLevelChanged;

  final Future<void> Function() onToggle;

  final Function(Map<String, dynamic>) onDetails;

  final Future<Map<String, dynamic>?> Function(String) getLevelData;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.selectedLevel,
    required this.isAdded,
    required this.onLevelChanged,
    required this.onToggle,
    required this.onDetails,
    required this.getLevelData,
  });

  @override
  Widget build(BuildContext context) {
    final exerciseId = exercise['id'] as int;

    return FutureBuilder<Map<String, dynamic>?>(
      key: ValueKey('$exerciseId-$selectedLevel'),

      future: getLevelData(selectedLevel),

      builder: (context, snapshot) {
        final levelData = snapshot.data;

        final sets = levelData?['sets'] ?? 0;
        final reps = levelData?['reps'] ?? 0;

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5EAF3)),
          ),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise Name
                Row(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      color: Color(0xFF1265E8),
                      size: 30,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        exercise['name'] ?? '',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Description
                Text(
                  exercise['description'] ?? '',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),

                const SizedBox(height: 16),

                // Level Dropdown
                const Text(
                  'Workout Level',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),

                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white24),
                  ),

                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedLevel,
                      isExpanded: true,
                      dropdownColor: Colors.white,

                      style: const TextStyle(color: Colors.black87),

                      items: const [
                        DropdownMenuItem(
                          value: 'Beginner',
                          child: Text('Beginner'),
                        ),
                        DropdownMenuItem(
                          value: 'Intermediate',
                          child: Text('Intermediate'),
                        ),
                        DropdownMenuItem(
                          value: 'Advanced',
                          child: Text('Advanced'),
                        ),
                      ],

                      onChanged: (value) {
                        if (value != null) {
                          onLevelChanged(value);
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Sets and Reps
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())
                else if (levelData == null)
                  const Text(
                    'Level data not found',
                    style: TextStyle(color: Colors.deepOrange),
                  )
                else
                  Row(
                    children: [
                      Expanded(child: _infoBox('Sets', sets.toString())),

                      const SizedBox(width: 12),

                      Expanded(child: _infoBox('Reps', reps.toString())),
                    ],
                  ),

                const SizedBox(height: 16),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: levelData == null
                            ? null
                            : () {
                                onDetails(levelData);
                              },

                        icon: const Icon(Icons.info_outline),

                        label: const Text('Details'),

                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1265E8),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    IconButton(
                      tooltip: isAdded
                          ? 'Remove from Workout Plan'
                          : 'Add to Workout Plan',
                      onPressed: () async {
                        await onToggle();
                      },
                      icon: Icon(
                        isAdded ? Icons.check_circle : Icons.add_circle_outline,
                        size: 28,
                        color: isAdded ? Colors.green : const Color(0xFF1265E8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Sets and Reps Box
  Widget _infoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FF),
        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.black54)),

          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1265E8),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
