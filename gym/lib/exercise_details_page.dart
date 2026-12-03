
import 'package:flutter/material.dart';

class ExerciseDetailsPage extends StatefulWidget {
  final String exerciseName;
  final String bodyPart;
  final String sets;
  final String reps;
  final String duration;

  const ExerciseDetailsPage({
    super.key,
    required this.exerciseName,
    required this.bodyPart,
    required this.sets,
    required this.reps,
    required this.duration,
  });

  @override
  State<ExerciseDetailsPage> createState() =>
      _ExerciseDetailsPageState();
}

class _ExerciseDetailsPageState
    extends State<ExerciseDetailsPage> {
  int currentSet = 1;
  bool isCompleted = false;

  final int totalSets = 3;

  final List<String> instructions = [
    'Prepare your body and get into the correct position.',
    'Hold the equipment with a comfortable grip.',
    'Perform the exercise slowly and with control.',
    'Return to the starting position and repeat.',
  ];

  void completeSet() {
    setState(() {
      if (currentSet < totalSets) {
        currentSet++;
      } else {
        isCompleted = true;
      }
    });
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
        title: const Text(
          'Exercise Details',
          style: TextStyle(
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

            // Exercise Image Area
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2EDFF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Center(
                child: Icon(
                  Icons.fitness_center,
                  size: 100,
                  color: Color(0xFF1265E8),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Exercise Name
            Text(
              widget.exerciseName,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              '${widget.bodyPart} Workout',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 22),

            // Exercise Information
            Row(
              children: [
                infoCard(
                  icon: Icons.fitness_center,
                  title: widget.sets,
                  subtitle: 'Sets',
                ),
                const SizedBox(width: 10),
                infoCard(
                  icon: Icons.repeat,
                  title: widget.reps,
                  subtitle: 'Reps',
                ),
                const SizedBox(width: 10),
                infoCard(
                  icon: Icons.access_time,
                  title: widget.duration,
                  subtitle: 'Duration',
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Instructions
            const Text(
              'How to Perform',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...List.generate(
              instructions.length,
              (index) => instructionCard(
                index + 1,
                instructions[index],
              ),
            ),

            const SizedBox(height: 25),

            // Workout Progress
            const Text(
              'Your Workout Progress',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Current Set',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isCompleted
                            ? 'Completed!'
                            : '$currentSet / $totalSets',
                        style: const TextStyle(
                          color: Color(0xFF1265E8),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  LinearProgressIndicator(
                    value: isCompleted
                        ? 1
                        : currentSet / totalSets,
                    minHeight: 9,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF1265E8),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isCompleted
                          ? null
                          : completeSet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF1265E8),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        isCompleted
                            ? 'Workout Completed'
                            : 'Complete Set',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 5,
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
              size: 25,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget instructionCard(int number, String instruction) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFE2EDFF),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Color(0xFF1265E8),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
