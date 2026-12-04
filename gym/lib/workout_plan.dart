
import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'exercise_details_page.dart';

// Exercise Model
class WorkoutExercise {
  final int? id;
  final String name;
  final String bodyPart;
  final String description;
  final String sets;
  final String reps;
  final String duration;
  final IconData icon;

  const WorkoutExercise({
    this.id,
    required this.name,
    required this.bodyPart,
    required this.description,
    required this.sets,
    required this.reps,
    required this.duration,
    required this.icon,
  });

  // Convert SQLite row to WorkoutExercise
  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    final int durationValue = map['duration'] as int? ?? 0;

    final int iconCode =
        map['icon_code_point'] as int? ?? Icons.fitness_center.codePoint;

    return WorkoutExercise(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      bodyPart: map['body_part_name']?.toString() ??
          map['bodyPart']?.toString() ??
          '',
      description: map['description']?.toString() ?? '',
      sets: map['sets'] == null ? '' : '${map['sets']} Sets',
      reps: map['reps'] == null || map['reps'] == 0
          ? ''
          : '${map['reps']} Reps',
      duration: durationValue > 0 ? '${durationValue}s' : '',
   icon: IconData(
  iconCode,
  fontFamily: map['icon_font_family'] as String?,
  fontPackage: map['icon_font_package'] as String?,
),
    );
  }
}

// Shared Workout Plan
class WorkoutPlan extends ChangeNotifier {
  WorkoutPlan._() {
    _initialLoad = load();
  }

  static final WorkoutPlan instance = WorkoutPlan._();

  final List<WorkoutExercise> exercises = [];

  late final Future<void> _initialLoad;

  bool isLoading = false;

  // Load selected exercises from SQLite
  Future<void> load() async {
    isLoading = true;
    notifyListeners();

    try {
      final rows = await DatabaseHelper.instance.getWorkoutPlan();

      exercises
        ..clear()
        ..addAll(
          rows.map((row) => WorkoutExercise.fromMap(row)),
        );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Check if exercise already exists
  bool contains(WorkoutExercise exercise) {
    return exercises.any(
      (item) =>
          item.id == exercise.id ||
          (item.name == exercise.name &&
              item.bodyPart == exercise.bodyPart),
    );
  }

  // Add exercise to SQLite
  Future<void> add(WorkoutExercise exercise) async {
    await _initialLoad;

    if (contains(exercise)) return;

    if (exercise.id == null) {
      exercises.add(exercise);
      notifyListeners();
      return;
    }

    await DatabaseHelper.instance.addToWorkoutPlan(exercise.id!);

    await load();
  }

  // Remove exercise from SQLite
  Future<void> remove(WorkoutExercise exercise) async {
    await _initialLoad;

    if (exercise.id == null) {
      exercises.removeWhere(
        (item) =>
            item.name == exercise.name &&
            item.bodyPart == exercise.bodyPart,
      );

      notifyListeners();
      return;
    }

    await DatabaseHelper.instance.removeFromWorkoutPlan(exercise.id!);

    await load();
  }

  // Clear all selected exercises
  Future<void> clear() async {
    await _initialLoad;

    await DatabaseHelper.instance.clearWorkoutPlan();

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

              // Loading
              if (WorkoutPlan.instance.isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              // Empty Basket
              else if (exercises.isEmpty)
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
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F1FF),
                                  borderRadius: BorderRadius.circular(12),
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
                                onPressed: () async {
                                  await WorkoutPlan.instance.remove(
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

              const SizedBox(height: 11),

              // Clear All Button
              if (exercises.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await WorkoutPlan.instance.clear();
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
