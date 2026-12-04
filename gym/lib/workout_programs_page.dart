
import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'workout_plan.dart';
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

class _WorkoutProgramsPageState extends State<WorkoutProgramsPage> {
  String selectedLevel = 'Beginner';

  final List<String> levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  late Future<List<WorkoutExercise>> exercisesFuture;

  @override
  void initState() {
    super.initState();

    // Read exercises from SQLite
    exercisesFuture = loadExercises();
  }

  // Get exercises from Database
  Future<List<WorkoutExercise>> loadExercises() async {
    final rows = await DatabaseHelper.instance
        .getExercisesByBodyPart(widget.bodyPart);

    return rows.map((row) {
      return WorkoutExercise.fromMap({
        ...row,
        'body_part_name': widget.bodyPart,
      });
    }).toList();
  }

  // Refresh exercises
  void refreshExercises() {
    setState(() {
      exercisesFuture = loadExercises();
    });
  }

  // Add exercise to Workout Plan
  Future<void> addExercise(WorkoutExercise exercise) async {
    if (WorkoutPlan.instance.contains(exercise)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This exercise is already in your plan',
          ),
        ),
      );

      return;
    }

    await WorkoutPlan.instance.add(exercise);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${exercise.name} added to your plan',
        ),
      ),
    );
  }

  // Remove exercise from Workout Plan
  Future<void> removeExercise(WorkoutExercise exercise) async {
    await WorkoutPlan.instance.remove(exercise);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${exercise.name} removed from your plan',
        ),
      ),
    );
  }

  // Open Exercise Details
  void openExerciseDetails(WorkoutExercise exercise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ExerciseDetailsPage(
            exercise: exercise,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      // APP BAR
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          widget.bodyPart,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: const [
          WorkoutBasketButton(),
          SizedBox(width: 10),
        ],
      ),

      // BODY
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,

        builder: (context, child) {
          final selectedExercises =
              WorkoutPlan.instance.exercises;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // MY WORKOUT PLAN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE5EAF3),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [
                          const Text(
                            'My Workout Plan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            '${selectedExercises.length} Selected',
                            style: const TextStyle(
                              color: Color(0xFF1265E8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      if (selectedExercises.isEmpty)
                        const Text(
                          'No exercises selected yet. Press + to add exercises.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        )

                      else
                        ...selectedExercises.map((exercise) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 8,
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 19,
                                ),

                                const SizedBox(width: 9),

                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      openExerciseDetails(exercise);
                                    },

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          exercise.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),

                                        Text(
                                          '${exercise.bodyPart} • ${exercise.sets} • ${exercise.reps}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    removeExercise(exercise);
                                  },

                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // HEADER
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
                        'Choose your exercises and build your plan.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // CHOOSE LEVEL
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
                    final isSelected =
                        selectedLevel == level;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: 7,
                        ),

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

                              borderRadius:
                                  BorderRadius.circular(12),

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

                // EXERCISES TITLE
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

                    FutureBuilder<List<WorkoutExercise>>(
                      future: exercisesFuture,

                      builder: (context, snapshot) {
                        final count =
                            snapshot.data?.length ?? 0;

                        return Text(
                          '$count Workouts',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // READ EXERCISES FROM SQLITE
                FutureBuilder<List<WorkoutExercise>>(
                  future: exercisesFuture,

                  builder: (context, snapshot) {
                    // Loading
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(40),

                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    // Error
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 45,
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Error loading exercises',
                            ),

                            const SizedBox(height: 10),

                            ElevatedButton(
                              onPressed: refreshExercises,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    }

                    final exercises = snapshot.data ?? [];

                    // Empty
                    if (exercises.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),

                          child: Column(
                            children: [
                              Icon(
                                Icons.fitness_center,
                                size: 55,
                                color: Colors.grey,
                              ),

                              SizedBox(height: 12),

                              Text(
                                'No exercises found',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Exercise List
                    return Column(
                      children: exercises.map((exercise) {
                        final isAdded =
                            WorkoutPlan.instance.contains(exercise);

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 15,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE5EAF3),
                            ),
                          ),

                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(18),

                            onTap: () {
                              openExerciseDetails(exercise);
                            },

                            child: Padding(
                              padding: const EdgeInsets.all(13),

                              child: Row(
                                children: [
                                  // EXERCISE ICON
                                  Container(
                                    width: 75,
                                    height: 85,

                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F1FF),
                                      borderRadius:
                                          BorderRadius.circular(14),
                                    ),

                                    child: Icon(
                                      exercise.icon,
                                      size: 40,
                                      color: const Color(0xFF1265E8),
                                    ),
                                  ),

                                  const SizedBox(width: 13),

                                  // EXERCISE INFORMATION
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          exercise.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          exercise.description,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),

                                        const SizedBox(height: 9),

                                        Text(
                                          '${exercise.sets} • ${exercise.reps}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black87,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          exercise.duration.isEmpty
                                              ? 'No duration'
                                              : exercise.duration,

                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ADD / REMOVE BUTTON
                                  IconButton(
                                    onPressed: () async {
                                      if (isAdded) {
                                        await removeExercise(exercise);
                                      } else {
                                        await addExercise(exercise);
                                      }
                                    },

                                    icon: Icon(
                                      isAdded
                                          ? Icons.check_circle
                                          : Icons.add_circle_outline,

                                      size: 28,

                                      color: isAdded
                                          ? Colors.green
                                          : const Color(0xFF1265E8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
