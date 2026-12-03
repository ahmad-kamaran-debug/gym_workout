
import 'package:flutter/material.dart';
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

  int get totalSets {
    final match = RegExp(
      r'\d+',
    ).firstMatch(widget.exercise.sets);

    return int.tryParse(match?.group(0) ?? '3') ?? 3;
  }

  bool get isAdded {
    return WorkoutPlan.instance.contains(widget.exercise);
  }

  void addOrRemoveExercise() {
    if (isAdded) {
      WorkoutPlan.instance.remove(widget.exercise);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exercise removed from your plan'),
        ),
      );
    } else {
      WorkoutPlan.instance.add(widget.exercise);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exercise added to your plan'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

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
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise image placeholder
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

                Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  exercise.bodyPart,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1265E8),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 20),

                // Exercise information
                Row(
                  children: [
                    Expanded(
                      child: infoCard(
                        Icons.repeat,
                        'Sets',
                        exercise.sets,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: infoCard(
                        Icons.fitness_center,
                        'Reps',
                        exercise.reps,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: infoCard(
                        Icons.access_time,
                        'Duration',
                        exercise.duration,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Description
                const Text(
                  'About Exercise',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  exercise.description,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 25),

                // How to perform
                const Text(
                  'How to Perform',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                instructionItem(
                  '1',
                  'Prepare your body',
                  'Start in the correct position before exercising.',
                ),

                instructionItem(
                  '2',
                  'Perform the movement',
                  'Move slowly and keep the correct body position.',
                ),

                instructionItem(
                  '3',
                  'Control your movement',
                  'Avoid sudden movements and focus on your technique.',
                ),

                const SizedBox(height: 25),

                // Workout progress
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

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: completedSets < totalSets
                              ? () {
                                  setState(() {
                                    completedSets++;
                                  });
                                }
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
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Add / Remove from plan
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: addOrRemoveExercise,
                    icon: Icon(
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
                    fontSize: 12,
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
