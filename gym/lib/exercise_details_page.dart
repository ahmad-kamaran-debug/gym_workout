import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'exercise_video_player.dart';
import 'models/workout_exercise.dart';
import 'workout_plan.dart';

class ExerciseDetailsPage extends StatefulWidget {
  final WorkoutExercise exercise;

  const ExerciseDetailsPage({super.key, required this.exercise});

  @override
  State<ExerciseDetailsPage> createState() => _ExerciseDetailsPageState();
}

class _ExerciseDetailsPageState extends State<ExerciseDetailsPage> {
  int completedSets = 0;

  bool isUpdatingPlan = false;

  // Get total sets
  int get totalSets {
    return widget.exercise.sets > 0 ? widget.exercise.sets : 3;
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
      final wasAdded = isAdded;

      if (wasAdded) {
        if (WorkoutPlan.instance.isPurchased(widget.exercise)) {
          await WorkoutPlan.instance.removePurchased(widget.exercise);
        } else {
          await WorkoutPlan.instance.removeFromCart(widget.exercise);
        }
      } else {
        await WorkoutPlan.instance.add(widget.exercise);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasAdded
                ? appWord(context, 'exerciseRemoved')
                : appWord(context, 'exerciseAdded'),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${appWord(context, 'errorUpdatingPlan')}: $error'),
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          appWord(context, 'exerciseDetails'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [WorkoutBasketButton(), SizedBox(width: 10)],
      ),

      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise icon
                Container(
                  width: double.infinity,
                  height: 210,
                  decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child:
                        exercise.videoUrl != null &&
                            exercise.videoUrl!.isNotEmpty
                        ? ExerciseVideoPlayer(url: exercise.videoUrl!)
                        : Image(image: exercise.image, fit: BoxFit.cover),
                  ),
                ),

                const SizedBox(height: 20),

                // Exercise name
                Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                // Body part
                Text(
                  appBodyPart(context, exercise.bodyPart),
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1265E8),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '\$${exercise.price}',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xFF16834A),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // Exercise information
                Row(
                  children: [
                    Expanded(
                      child: infoCard(
                        Icons.repeat,
                        appWord(context, 'sets'),
                        exercise.sets > 0 ? '${exercise.sets}' : 'N/A',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: infoCard(
                        Icons.fitness_center,
                        appWord(context, 'reps'),
                        exercise.reps > 0 ? '${exercise.reps}' : 'N/A',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // About exercise
                Text(
                  appWord(context, 'aboutExercise'),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text(
                  exercise.description.isEmpty
                      ? appWord(context, 'noDescription')
                      : exercise.description,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 25),

                // How to perform
                Text(
                  appWord(context, 'howToPerform'),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    'Use the ${exercise.equipment} and keep your movement controlled. ${exercise.description}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Workout progress
                Text(
                  appWord(context, 'yourWorkout'),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            appWord(context, 'completedSets'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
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

                      LinearProgressIndicator(
                        value: completedSets / totalSets,
                        minHeight: 9,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF1265E8),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: completedSets < totalSets
                              ? completeSet
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1265E8),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                          ),
                          child: Text(
                            completedSets < totalSets
                                ? appWord(context, 'completeSet')
                                : appWord(context, 'workoutCompleted'),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (completedSets > 0)
                        Center(
                          child: TextButton(
                            onPressed: resetSets,
                            child: Text(appWord(context, 'resetProgress')),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Add or remove from plan
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isUpdatingPlan ? null : addOrRemoveExercise,
                    icon: isUpdatingPlan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            isAdded
                                ? Icons.remove_circle_outline
                                : Icons.add_circle_outline,
                          ),
                    label: Text(
                      isAdded
                          ? appWord(context, 'removeFromPlan')
                          : appWord(context, 'addToBasket'),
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

  // Information card
  Widget infoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1265E8), size: 23),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Instruction item
  Widget instructionItem(String number, String title, String description) {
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
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
