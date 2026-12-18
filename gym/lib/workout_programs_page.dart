import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'data/exercises.dart';
import 'models/workout_exercise.dart';
import 'exercise_details_page.dart';
import 'workout_plan.dart';

const _blue = Color(0xFF1265E8);
const _ink = Color(0xFF17243B);
const _muted = Color(0xFF65718A);
const _page = Color(0xFFF7F8FC);

class WorkoutProgramsPage extends StatefulWidget {
  final String bodyPart;

  const WorkoutProgramsPage({super.key, required this.bodyPart});

  @override
  State<WorkoutProgramsPage> createState() => _WorkoutProgramsPageState();
}

class _WorkoutProgramsPageState extends State<WorkoutProgramsPage> {
  late final List<WorkoutExercise> exercises;
  String? bodyPartImagePath;
  String selectedLevel = 'Beginner';

  @override
  void initState() {
    super.initState();
    exercises = exercisesForBodyPart(widget.bodyPart);
    for (final part in bodyParts) {
      if (part.name == widget.bodyPart) bodyPartImagePath = part.imagePath;
    }
  }

  Future<void> toggleExercise(WorkoutExercise sourceExercise) async {
    final exercise = sourceExercise.forLevel(selectedLevel);
    final plan = WorkoutPlan.instance;
    if (plan.isPurchased(exercise)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appWord(context, 'alreadyPurchased'),
          ),
        ),
      );
      return;
    }
    final wasAdded = plan.isInCart(exercise);
    if (wasAdded) {
      await plan.removeFromCart(exercise);
    } else {
      await plan.add(exercise);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          appWord(context, wasAdded ? 'removedFromPlan' : 'addedToPlan'),
        ),
      ),
    );
  }

  void openExerciseDetails(WorkoutExercise exercise) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            ExerciseDetailsPage(exercise: exercise.forLevel(selectedLevel)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: WorkoutPlan.instance,
        builder: (context, _) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHero(context)),
            SliverToBoxAdapter(child: _buildWorkoutContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      height: 390 + topInset,
      padding: EdgeInsets.fromLTRB(24, topInset + 10, 24, 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF07152C), Color(0xFF152B4A), Color(0xFF263B59)],
        ),
      ),
      child: Stack(
        children: [
          if (bodyPartImagePath != null)
            Positioned.fill(
              child: Image.asset(
                bodyPartImagePath!,
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xF807152C),
                    const Color(0xB807152C),
                    const Color(0x3015254A),
                  ],
                  stops: const [0, 0.48, 1],
                ),
              ),
            ),
          ),
          if (bodyPartImagePath == null)
            Positioned(
              right: -34,
              bottom: 8,
              child: Icon(
                _bodyPartIcon(widget.bodyPart),
                size: 270,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _roundHeroButton(
                    icon: Icons.arrow_back_ios_new,
                    onPressed: () => Navigator.pop(context),
                  ),
                  _roundHeroButton(
                    icon: Icons.assignment_outlined,
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const WorkoutBasketSheet(),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Icon(
                _bodyPartIcon(widget.bodyPart),
                size: 54,
                color: Colors.white,
              ),
              const SizedBox(height: 10),
              Text(
                appBodyPart(context, widget.bodyPart),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 43,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                appWord(context, 'workout'),
                style: const TextStyle(
                  color: _blue,
                  fontSize: 46,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                appWord(
                  context,
                  'buildStronger',
                  values: {
                    'bodyPart': appBodyPart(context, widget.bodyPart).toLowerCase(),
                  },
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roundHeroButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Theme.of(context).colorScheme.onSurface, size: 22),
      ),
    );
  }

  Widget _buildWorkoutContent() {
    return Container(
      transform: Matrix4.translationValues(0, -24, 0),
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _levelChip('Beginner', Icons.bolt),
              const SizedBox(width: 8),
              _levelChip('Intermediate', Icons.bar_chart),
              const SizedBox(width: 8),
              _levelChip('Advanced', Icons.star),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Container(
                width: 5,
                height: 30,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  appWord(context, 'exercises'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                appWord(
                  context,
                  'workoutCount',
                  values: {'count': '${exercises.length}'},
                ),
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (exercises.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  appWord(context, 'noExercises'),
                  style: const TextStyle(color: _muted),
                ),
              ),
            )
          else
            ...exercises.asMap().entries.map((entry) {
              final exercise = entry.value;
              final isAdded = WorkoutPlan.instance.contains(exercise);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ExerciseCard(
                  index: entry.key + 1,
                  exercise: exercise,
                  selectedLevel: selectedLevel,
                  isAdded: isAdded,
                  onOpen: () => openExerciseDetails(exercise),
                  onToggle: () => toggleExercise(exercise),
                ),
              );
            }),
          
        ],
      ),
    );
  }

  Widget _levelChip(String level, IconData icon) {
    final isSelected = selectedLevel == level;
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Material(
        color: isSelected
            ? _blue
            : darkMode
            ? const Color(0xFF2A2A2A)
            : const Color(0xFFF0F2FA),
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => setState(() => selectedLevel = level),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: isSelected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    appWord(
                      context,
                      level == 'Beginner'
                          ? 'beginner'
                          : level == 'Intermediate'
                          ? 'intermediate'
                          : 'advanced',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _bodyPartIcon(String bodyPart) {
    switch (bodyPart.toLowerCase()) {
      case 'abs':
        return Icons.accessibility_new;
      case 'legs':
        return Icons.directions_walk;
      case 'back':
        return Icons.airline_seat_recline_normal;
      default:
        return Icons.fitness_center;
    }
  }
}

class _ExerciseCard extends StatelessWidget {
  final int index;
  final WorkoutExercise exercise;
  final String selectedLevel;
  final bool isAdded;
  final VoidCallback onOpen;
  final Future<void> Function() onToggle;

  const _ExerciseCard({
    required this.index,
    required this.exercise,
    required this.selectedLevel,
    required this.isAdded,
    required this.onOpen,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final sets = exercise.setsFor(selectedLevel);
    final reps = exercise.repsFor(selectedLevel);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF333333)
                  : const Color(0xFFE7EAF3),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A17243B),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 86,
                  height: 100,
                  child: Image(image: exercise.image, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$index. ${exercise.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white70
                            : _muted,
                        height: 1.2,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${appWord(context, 'equipment')}: ${exercise.equipment}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _blue,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${exercise.priceFor(selectedLevel).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF16834A),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 10,
                      runSpacing: 5,
                      children: [
                        _metaItem(context, Icons.fitness_center, '${appWord(context, 'sets')} $sets'),
                        _metaItem(context, Icons.repeat, '${appWord(context, 'reps')} $reps'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: _blue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 2),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: isAdded
                        ? appWord(context, 'inYourPlan')
                        : appWord(context, 'addToBasket'),
                    onPressed: () async => onToggle(),
                    icon: Icon(
                      isAdded ? Icons.check_circle : Icons.add_circle_outline,
                      color: isAdded ? Colors.green : _blue,
                      size: 23,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaItem(BuildContext context, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _blue, size: 15),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 10),
        ),
      ],
    );
  }
}
