import 'package:flutter/material.dart';

import 'models/workout_exercise.dart';
import 'exercise_details_page.dart';

class WorkoutPlan extends ChangeNotifier {
  WorkoutPlan._();

  static final instance = WorkoutPlan._();

  // Exercises waiting to be purchased.
  final List<WorkoutExercise> cart = [];
  // Exercises purchased by the user and shown in My Workouts.
  final List<WorkoutExercise> exercises = [];
  bool get isLoading => false;

  bool contains(WorkoutExercise exercise) =>
      isInCart(exercise) || isPurchased(exercise);

  bool isInCart(WorkoutExercise exercise) => cart.any(
    (item) => item.name == exercise.name && item.bodyPart == exercise.bodyPart,
  );

  bool isPurchased(WorkoutExercise exercise) => exercises.any(
    (item) => item.name == exercise.name && item.bodyPart == exercise.bodyPart,
  );

  Future<void> add(WorkoutExercise exercise) async {
    if (contains(exercise)) return;
    cart.add(exercise);
    notifyListeners();
  }

  Future<void> remove(WorkoutExercise exercise) async {
    await removeFromCart(exercise);
  }

  Future<void> removeFromCart(WorkoutExercise exercise) async {
    cart.removeWhere(
      (item) =>
          item.name == exercise.name && item.bodyPart == exercise.bodyPart,
    );
    notifyListeners();
  }

  Future<void> removePurchased(WorkoutExercise exercise) async {
    exercises.removeWhere(
      (item) =>
          item.name == exercise.name && item.bodyPart == exercise.bodyPart,
    );
    notifyListeners();
  }

  Future<void> clear() async {
    cart.clear();
    notifyListeners();
  }

  Future<int> purchaseCart() async {
    final purchasedCount = cart.length;
    exercises.addAll(cart);
    cart.clear();
    notifyListeners();
    return purchasedCount;
  }
}

class WorkoutBasketButton extends StatelessWidget {
  const WorkoutBasketButton({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: WorkoutPlan.instance,
    builder: (context, child) => IconButton(
      tooltip: 'My Workout Plan',
      onPressed: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const WorkoutBasketSheet(),
      ),
      icon: Badge(
        label: Text('${WorkoutPlan.instance.cart.length}'),
        isLabelVisible: WorkoutPlan.instance.cart.isNotEmpty,
        child: const Icon(Icons.assignment_outlined, color: Colors.black87),
      ),
    ),
  );
}

class WorkoutBasketSheet extends StatelessWidget {
  const WorkoutBasketSheet({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: WorkoutPlan.instance,
    builder: (context, child) {
      final exercises = WorkoutPlan.instance.cart;
      final total = exercises.fold<double>(0, (sum, item) => sum + item.price);
      return Container(
        height: MediaQuery.sizeOf(context).height * .72,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Workout Plan',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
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
            if (exercises.isEmpty)
              const Expanded(
                child: Center(child: Text('Your workout plan is empty')),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image(
                          image: exercise.image,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(exercise.name),
                      subtitle: Text(
                        '${exercise.sets} sets × ${exercise.reps} reps  •  \$${exercise.price.toStringAsFixed(2)}',
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ExerciseDetailsPage(exercise: exercise),
                          ),
                        );
                      },
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => WorkoutPlan.instance.remove(exercise),
                      ),
                    );
                  },
                ),
              ),
            if (exercises.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Total: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16834A),
                    ),
                  ),
                ),
              ),
            if (exercises.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: const Color(0xFF1265E8),
                      ),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final count = await WorkoutPlan.instance.purchaseCart();
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              '$count exercise${count == 1 ? '' : 's'} added to My Workouts',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: Text('Buy • \$${total.toStringAsFixed(2)}'),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: WorkoutPlan.instance.clear,
                      child: const Text(
                        'Clear Basket',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}
