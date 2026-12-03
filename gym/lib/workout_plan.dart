
import 'package:flutter/material.dart';
import 'exercise_details_page.dart';

// Exercise Model
class WorkoutExercise {
  final String name;
  final String bodyPart;
  final String description;
  final String sets;
  final String reps;
  final String duration;
  final IconData icon;

  const WorkoutExercise({
    required this.name,
    required this.bodyPart,
    required this.description,
    required this.sets,
    required this.reps,
    required this.duration,
    required this.icon,
  });
}

// Shared Workout Plan
class WorkoutPlan extends ChangeNotifier {
  WorkoutPlan._();

  static final WorkoutPlan instance = WorkoutPlan._();

  final List<WorkoutExercise> exercises = [];

  // Check if exercise already exists
  bool contains(WorkoutExercise exercise) {
    return exercises.any(
      (item) =>
          item.name == exercise.name &&
          item.bodyPart == exercise.bodyPart,
    );
  }

  // Add exercise
  void add(WorkoutExercise exercise) {
    if (contains(exercise)) return;

    exercises.add(exercise);
    notifyListeners();
  }

  // Remove exercise
  void remove(WorkoutExercise exercise) {
    exercises.removeWhere(
      (item) =>
          item.name == exercise.name &&
          item.bodyPart == exercise.bodyPart,
    );

    notifyListeners();
  }

  // Clear all exercises
  void clear() {
    exercises.clear();
    notifyListeners();
  }
}

// Basket Button
class WorkoutBasketButton extends StatelessWidget {
  const WorkoutBasketButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WorkoutPlan.instance,
      builder: (context, child) {
        final count = WorkoutPlan.instance.exercises.length;

        return IconButton(
          tooltip: 'My Workout Plan',
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) {
                return const WorkoutBasketSheet();
              },
            );
          },
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.assignment_outlined,
                color: Colors.black87,
                size: 27,
              ),

              if (count > 0)
                Positioned(
                  right: -8,
                  top: -7,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// Workout Basket
class WorkoutBasketSheet extends StatelessWidget {
  const WorkoutBasketSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WorkoutPlan.instance,
      builder: (context, child) {
        final exercises = WorkoutPlan.instance.exercises;

        return Container(
          height: MediaQuery.of(context).size.height * 0.72,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top handle
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Workout Plan',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${exercises.length} Selected',
                    style: const TextStyle(
                      color: Color(0xFF1265E8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Empty Basket
              if (exercises.isEmpty)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Your workout plan is empty',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Add exercises using the + button',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )

              // Selected Exercises
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: exercises.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 8);
                    },
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),

                        // Open Exercise Details
                        onTap: () {
                          Navigator.pop(context);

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
                        },

                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FB),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              // Exercise Icon
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F1FF),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  exercise.icon,
                                  color: const Color(0xFF1265E8),
                                  size: 25,
                                ),
                              ),

                              const SizedBox(width: 12),

                              // Exercise Information
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      exercise.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      '${exercise.bodyPart} • ${exercise.sets} • ${exercise.reps}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),

                                    const SizedBox(height: 3),

                                    Text(
                                      exercise.duration,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),

                              // Remove Button
                              IconButton(
                                onPressed: () {
                                  WorkoutPlan.instance.remove(
                                    exercise,
                                  );
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 12),

              // Clear All Button
              if (exercises.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      WorkoutPlan.instance.clear();
                    },
                    child: const Text(
                      'Clear All Exercises',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1265E8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
