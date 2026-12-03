
import 'package:flutter/material.dart';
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

  final Map<String, List<WorkoutExercise>> workouts = {
    'Chest': [
      WorkoutExercise(
        name: 'Bench Press',
        bodyPart: 'Chest',
        description: 'Build chest strength',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '10 min',
        icon: Icons.fitness_center,
      ),
      WorkoutExercise(
        name: 'Incline Dumbbell Press',
        bodyPart: 'Chest',
        description: 'Train your upper chest',
        sets: '3 Sets',
        reps: '10 Reps',
        duration: '10 min',
        icon: Icons.sports_gymnastics,
      ),
      WorkoutExercise(
        name: 'Chest Fly',
        bodyPart: 'Chest',
        description: 'Train chest muscles',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '8 min',
        icon: Icons.open_in_full,
      ),
      WorkoutExercise(
        name: 'Push Ups',
        bodyPart: 'Chest',
        description: 'Improve chest strength',
        sets: '3 Sets',
        reps: '15 Reps',
        duration: '7 min',
        icon: Icons.accessibility_new,
      ),
      WorkoutExercise(
        name: 'Chest Dips',
        bodyPart: 'Chest',
        description: 'Chest and triceps workout',
        sets: '3 Sets',
        reps: '8 Reps',
        duration: '8 min',
        icon: Icons.sports,
      ),
    ],

    'Abs': [
      WorkoutExercise(
        name: 'Crunches',
        bodyPart: 'Abs',
        description: 'Train abdominal muscles',
        sets: '3 Sets',
        reps: '15 Reps',
        duration: '5 min',
        icon: Icons.accessibility_new,
      ),
      WorkoutExercise(
        name: 'Plank',
        bodyPart: 'Abs',
        description: 'Build core strength',
        sets: '3 Sets',
        reps: '30 sec',
        duration: '5 min',
        icon: Icons.timer,
      ),
      WorkoutExercise(
        name: 'Leg Raises',
        bodyPart: 'Abs',
        description: 'Train lower abs',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '6 min',
        icon: Icons.fitness_center,
      ),
    ],

    'Arms': [
      WorkoutExercise(
        name: 'Dumbbell Bicep Curl',
        bodyPart: 'Arms',
        description: 'Build biceps strength',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '7 min',
        icon: Icons.fitness_center,
      ),
      WorkoutExercise(
        name: 'Bench Tricep Dip',
        bodyPart: 'Arms',
        description: 'Train triceps muscles',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '7 min',
        icon: Icons.sports_gymnastics,
      ),
      WorkoutExercise(
        name: 'Hammer Curl',
        bodyPart: 'Arms',
        description: 'Arm and forearm strength',
        sets: '3 Sets',
        reps: '10 Reps',
        duration: '6 min',
        icon: Icons.sports,
      ),
    ],

    'Shoulders': [
      WorkoutExercise(
        name: 'Shoulder Press',
        bodyPart: 'Shoulders',
        description: 'Build shoulder strength',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '8 min',
        icon: Icons.fitness_center,
      ),
      WorkoutExercise(
        name: 'Lateral Raises',
        bodyPart: 'Shoulders',
        description: 'Train side shoulders',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '7 min',
        icon: Icons.sports_gymnastics,
      ),
    ],

    'Back': [
      WorkoutExercise(
        name: 'Lat Pulldown',
        bodyPart: 'Back',
        description: 'Build back strength',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '8 min',
        icon: Icons.fitness_center,
      ),
      WorkoutExercise(
        name: 'Seated Cable Row',
        bodyPart: 'Back',
        description: 'Train back muscles',
        sets: '3 Sets',
        reps: '10 Reps',
        duration: '8 min',
        icon: Icons.sports,
      ),
    ],

    'Legs': [
      WorkoutExercise(
        name: 'Squats',
        bodyPart: 'Legs',
        description: 'Build leg strength',
        sets: '3 Sets',
        reps: '15 Reps',
        duration: '8 min',
        icon: Icons.fitness_center,
      ),
      WorkoutExercise(
        name: 'Lunges',
        bodyPart: 'Legs',
        description: 'Train leg muscles',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '7 min',
        icon: Icons.directions_walk,
      ),
    ],

    'Forearms': [
      WorkoutExercise(
        name: 'Wrist Curls',
        bodyPart: 'Forearms',
        description: 'Strengthen your forearms',
        sets: '3 Sets',
        reps: '15 Reps',
        duration: '6 min',
        icon: Icons.fitness_center,
      ),
    ],

    'Full Body': [
      WorkoutExercise(
        name: 'Burpees',
        bodyPart: 'Full Body',
        description: 'Full body exercise',
        sets: '3 Sets',
        reps: '12 Reps',
        duration: '8 min',
        icon: Icons.accessibility_new,
      ),
      WorkoutExercise(
        name: 'Jumping Jacks',
        bodyPart: 'Full Body',
        description: 'Improve overall fitness',
        sets: '3 Sets',
        reps: '20 Reps',
        duration: '5 min',
        icon: Icons.directions_run,
      ),
    ],
  };

  List<WorkoutExercise> get currentWorkouts {
    return workouts[widget.bodyPart] ?? [];
  }

  void addExercise(WorkoutExercise exercise) {
    if (WorkoutPlan.instance.contains(exercise)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This exercise is already in your plan'),
        ),
      );
      return;
    }

    WorkoutPlan.instance.add(exercise);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${exercise.name} added to your plan'),
      ),
    );
  }

  void removeExercise(WorkoutExercise exercise) {
    WorkoutPlan.instance.remove(exercise);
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
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,
        builder: (context, child) {
          final selectedExercises = WorkoutPlan.instance.exercises;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // My Workout Plan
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
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 19,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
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
                    final isSelected = selectedLevel == level;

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

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

                ...currentWorkouts.map((exercise) {
                  final isAdded =
                      WorkoutPlan.instance.contains(exercise);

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
                            builder: (context) =>
                                ExerciseDetailsPage(
                              exercise: exercise,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          children: [
                            Container(
                              width: 75,
                              height: 85,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F1FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                exercise.icon,
                                size: 40,
                                color: const Color(0xFF1265E8),
                              ),
                            ),
                            const SizedBox(width: 13),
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
                                    exercise.duration,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                if (isAdded) {
                                  removeExercise(exercise);
                                } else {
                                  addExercise(exercise);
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
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
