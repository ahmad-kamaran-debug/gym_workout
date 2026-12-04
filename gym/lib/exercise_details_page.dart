
import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'workout_plan.dart';

class ExerciseDetailsPage extends StatefulWidget {
  final WorkoutExercise exercise;

  const ExerciseDetailsPage({
    super.key,
    required this.exercise,
  });

  @override
  State<ExerciseDetailsPage> createState() =>
      _ExerciseDetailsPageState();
}

class _ExerciseDetailsPageState
    extends State<ExerciseDetailsPage> {
  int completedSets = 0;

  late Future<List<Map<String, dynamic>>> stepsFuture;

  bool isUpdatingPlan = false;

  @override
  void initState() {
    super.initState();

    stepsFuture = loadExerciseSteps();
  }

  // Get exercise steps from SQLite
  Future<List<Map<String, dynamic>>> loadExerciseSteps() async {
    final exerciseId = widget.exercise.id;

    if (exerciseId == null) {
      return [];
    }

    return await DatabaseHelper.instance.getExerciseSteps(
      exerciseId,
    );
  }

  // Get total sets
  int get totalSets {
    final match = RegExp(r'\d+').firstMatch(
      widget.exercise.sets,
    );

    return int.tryParse(match?.group(0) ?? '3') ?? 3;
  }

  // Check if exercise is already added
  bool get isAdded {
    return WorkoutPlan.instance.contains(widget.exercise);
  }

  // Add or remove exercise
  Future<void> addOrRemoveExercise() async {
    if (isUpdatingPlan) return;

    setState(() {
      isUpdatingPlan = true;
    });

    try {
      if (isAdded) {
        await WorkoutPlan.instance.remove(widget.exercise);
      } else {
        await WorkoutPlan.instance.add(widget.exercise);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdded
                ? 'Exercise added to your plan'
                : 'Exercise removed from your plan',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdatingPlan = false;
        });
      }
    }
  }

  // Complete one set
  void completeSet() {
    if (completedSets >= totalSets) return;

    setState(() {
      completedSets++;
    });
  }

  // Reset completed sets
  void resetSets() {
    setState(() {
      completedSets = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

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

        title: const Text(
          'Exercise Details',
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

      // BODY
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,

        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // EXERCISE IMAGE / ICON
                Container(
                  width: double.infinity,
                  height: 210,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1FF),
                    borderRadius: BorderRadius.circular(22),
                  ),

                  child: Icon(
                    exercise.icon,
                    size: 100,
                    color: const Color(0xFF1265E8),
                  ),
                ),

                const SizedBox(height: 20),

                // EXERCISE NAME
                Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                // BODY PART
                Text(
                  exercise.bodyPart,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1265E8),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 20),

                // EXERCISE INFORMATION
                Row(
                  children: [
                    Expanded(
                      child: infoCard(
                        Icons.repeat,
                        'Sets',
                        exercise.sets.isEmpty
                            ? 'N/A'
                            : exercise.sets,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: infoCard(
                        Icons.fitness_center,
                        'Reps',
                        exercise.reps.isEmpty
                            ? 'N/A'
                            : exercise.reps,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: infoCard(
                        Icons.access_time,
                        'Duration',
                        exercise.duration.isEmpty
                            ? 'N/A'
                            : exercise.duration,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ABOUT EXERCISE
                const Text(
                  'About Exercise',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  exercise.description.isEmpty
                      ? 'No description available.'
                      : exercise.description,

                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 25),

                // HOW TO PERFORM
                const Text(
                  'How to Perform',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // READ STEPS FROM SQLITE
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: stepsFuture,

                  builder: (context, snapshot) {
                    // Loading
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    // Error
                    if (snapshot.hasError) {
                      return const Text(
                        'Error loading exercise steps.',
                        style: TextStyle(
                          color: Colors.red,
                        ),
                      );
                    }

                    final steps = snapshot.data ?? [];

                    // No Steps
                    if (steps.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: const Text(
                          'No instructions available for this exercise yet.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }

                    // Display Steps
                    return Column(
                      children: steps.map((step) {
                        return instructionItem(
                          step['step_number'].toString(),
                          step['title'].toString(),
                          step['description'].toString(),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 25),

                // WORKOUT PROGRESS
                const Text(
                  'Your Workout',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [
                          const Text(
                            'Completed Sets',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            '$completedSets / $totalSets',

                            style: const TextStyle(
                              color: Color(0xFF1265E8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 13),

                      // PROGRESS BAR
                      LinearProgressIndicator(
                        value: totalSets == 0
                            ? 0
                            : completedSets / totalSets,

                        minHeight: 9,

                        backgroundColor: Colors.grey.shade200,

                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          Color(0xFF1265E8),
                        ),

                        borderRadius: BorderRadius.circular(10),
                      ),

                      const SizedBox(height: 18),

                      // COMPLETE SET BUTTON
                      SizedBox(
                        width: double.infinity,

                        child: ElevatedButton(
                          onPressed: completedSets < totalSets
                              ? completeSet
                              : null,

                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF1265E8),

                            foregroundColor: Colors.white,

                            padding: const EdgeInsets.all(14),
                          ),

                          child: Text(
                            completedSets < totalSets
                                ? 'Complete Set'
                                : 'Workout Completed',
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // RESET BUTTON
                      if (completedSets > 0)
                        Center(
                          child: TextButton(
                            onPressed: resetSets,
                            child: const Text(
                              'Reset Progress',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ADD / REMOVE FROM PLAN
                SizedBox(
                  width: double.infinity,

                  child: OutlinedButton.icon(
                    onPressed: isUpdatingPlan
                        ? null
                        : addOrRemoveExercise,

                    icon: isUpdatingPlan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            isAdded
                                ? Icons.remove_circle_outline
                                : Icons.add_circle_outline,
                          ),

                    label: Text(
                      isAdded
                          ? 'Remove from My Plan'
                          : 'Add to My Plan',
                    ),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: isAdded
                          ? Colors.red
                          : const Color(0xFF1265E8),

                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // INFORMATION CARD
  Widget infoCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF1265E8),
            size: 23,
          ),

          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            textAlign: TextAlign.center,

            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // INSTRUCTION ITEM
  Widget instructionItem(
    String number,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          CircleAvatar(
            radius: 16,

            backgroundColor: const Color(0xFFE8F1FF),

            child: Text(
              number,

              style: const TextStyle(
                color: Color(0xFF1265E8),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  description,

                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
