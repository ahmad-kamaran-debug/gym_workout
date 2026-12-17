import 'package:flutter/material.dart';

import 'exercise_details_page.dart';
import 'workout_plan.dart';

class MyWorkoutPage extends StatelessWidget {
  const MyWorkoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        title: const Text(
          'My Workouts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,
        builder: (context, _) {
          final plan = WorkoutPlan.instance;
          if (plan.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (plan.exercises.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fitness_center_outlined,
                      size: 54,
                      color: Color(0xFF9AA6B8),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'No workouts added yet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Add exercises to your basket and buy them to see them here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF65718A)),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: plan.exercises.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final exercise = plan.exercises[index];
              return Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE5EAF3)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE8F1FF),
                    backgroundImage: exercise.image,
                    child: const SizedBox.shrink(),
                  ),
                  title: Text(
                    exercise.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${exercise.bodyPart}  •  ${exercise.sets} sets × ${exercise.reps} reps  •  \$${exercise.price.toStringAsFixed(2)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove from My Workouts',
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Color(0xFF738099),
                    ),
                    onPressed: () =>
                        WorkoutPlan.instance.removePurchased(exercise),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ExerciseDetailsPage(exercise: exercise),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
