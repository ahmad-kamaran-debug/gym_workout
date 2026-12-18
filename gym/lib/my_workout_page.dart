import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'exercise_details_page.dart';
import 'workout_plan.dart';

class MyWorkoutPage extends StatelessWidget {
  const MyWorkoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          appWord(context, 'myWorkouts'),
          style: const TextStyle(fontWeight: FontWeight.bold),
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
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fitness_center_outlined,
                        size: 54, color: Color(0xFF9AA6B8)),
                    const SizedBox(height: 14),
                    Text(appWord(context, 'noWorkoutsYet'),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(appWord(context, 'addExercisesHint'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              _ScheduleHeader(exerciseCount: plan.exercises.length),
              const SizedBox(height: 14),
              for (var day = 0; day < 7; day++)
                _DayCard(dayIndex: day, exercises: plan.weeklySchedule[day] ?? []),
            ],
          );
        },
      ),
    );
  }
}

class _ScheduleHeader extends StatelessWidget {
  const _ScheduleHeader({required this.exerciseCount});
  final int exerciseCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [colors.primary, colors.primary.withValues(alpha: .76)],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appWord(context, 'weeklyWorkoutPlan'),
                    style: const TextStyle(color: Colors.white,
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(appWord(context, 'weeklyExerciseCount',
                    values: {'count': '$exerciseCount'}),
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.auto_awesome, color: Colors.white),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.dayIndex, required this.exercises});
  final int dayIndex;
  final List exercises;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRestDay = exercises.isEmpty;
    final dayName = appWord(context, WorkoutPlan.dayKeys[dayIndex]);

    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: isRestDay
                      ? colors.tertiaryContainer
                      : colors.primaryContainer,
                  child: Icon(
                    isRestDay ? Icons.hotel_rounded : Icons.fitness_center,
                    size: 18,
                    color: isRestDay
                        ? colors.onTertiaryContainer
                        : colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(dayName,
                      style: const TextStyle(fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ),
                if (isRestDay)
                  Chip(
                    label: Text(appWord(context, 'restDay')),
                    visualDensity: VisualDensity.compact,
                  )
                else
                  Text(appWord(context, 'exerciseCount',
                      values: {'count': '${exercises.length}'}),
                      style: TextStyle(color: colors.onSurfaceVariant,
                          fontSize: 12)),
              ],
            ),
            if (isRestDay)
              Padding(
                padding: const EdgeInsets.fromLTRB(46, 8, 0, 2),
                child: Text(appWord(context, 'recoveryDay'),
                    style: TextStyle(color: colors.onSurfaceVariant)),
              )
            else ...[
              const SizedBox(height: 8),
              for (final exercise in exercises)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image(image: exercise.image, width: 48,
                            height: 48, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute<void>(
                              builder: (_) => ExerciseDetailsPage(
                                  exercise: exercise),
                            )),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(exercise.name, maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text('${appBodyPart(context, exercise.bodyPart)} • '
                                  '${exercise.sets} ${appWord(context, 'sets')} × '
                                  '${exercise.reps} ${appWord(context, 'reps')}',
                                  style: TextStyle(fontSize: 11,
                                      color: colors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<int>(
                        tooltip: appWord(context, 'moveToAnotherDay'),
                        icon: const Icon(Icons.edit_calendar_outlined),
                        onSelected: (newDay) =>
                            WorkoutPlan.instance.moveExerciseToDay(
                                exercise, newDay),
                        itemBuilder: (context) => [
                          for (var day = 0; day < 7; day++)
                            PopupMenuItem<int>(
                              value: day,
                              child: Text(appWord(context,
                                  WorkoutPlan.dayKeys[day])),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
