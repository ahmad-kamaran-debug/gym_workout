import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'models/workout_exercise.dart';
import 'exercise_details_page.dart';

class SwimmingMembershipOffer {
  const SwimmingMembershipOffer({
    required this.purchaseId,
    required this.totalAmount,
    required this.offerStatus,
    required this.createdAt,
    this.customerId,
    this.activatedAt,
    this.expiresAt,
  });

  final String purchaseId;
  final String? customerId;
  final double totalAmount;
  final String offerStatus;
  final DateTime createdAt;
  final DateTime? activatedAt;
  final DateTime? expiresAt;

  String get status {
    if (activatedAt == null) return offerStatus;
    if (expiresAt == null || !DateTime.now().isBefore(expiresAt!)) {
      return 'expired';
    }
    return 'active';
  }

  bool get canActivate => offerStatus == 'available' && activatedAt == null;

  int get remainingDays {
    if (status != 'active' || expiresAt == null) return 0;
    final seconds = expiresAt!.difference(DateTime.now()).inSeconds;
    return (seconds / Duration.secondsPerDay).ceil().clamp(0, 30).toInt();
  }

  SwimmingMembershipOffer activate(DateTime date) => SwimmingMembershipOffer(
    purchaseId: purchaseId,
    customerId: customerId,
    totalAmount: totalAmount,
    offerStatus: 'active',
    createdAt: createdAt,
    activatedAt: date,
    expiresAt: date.add(const Duration(days: 30)),
  );
}

/// A workout included in an order, held in memory for the current app session.
class PurchasedWorkout {
  const PurchasedWorkout({required this.exercise, required this.purchasedAt});

  final WorkoutExercise exercise;
  final DateTime purchasedAt;

  DateTime get expiresAt => purchasedAt.add(const Duration(days: 30));
  bool get isActive => DateTime.now().isBefore(expiresAt);
  int get remainingDays => isActive
      ? (expiresAt.difference(DateTime.now()).inSeconds / Duration.secondsPerDay)
            .ceil()
            .clamp(0, 30)
            .toInt()
      : 0;
}

class WorkoutPlan extends ChangeNotifier {
  WorkoutPlan._();

  static final instance = WorkoutPlan._();

  final List<SwimmingMembershipOffer> _offers = [];
  final List<PurchasedWorkout> _purchasedWorkouts = [];
  final Set<String> _recordedPurchaseIds = {};
  SwimmingMembershipOffer? lastPurchaseOffer;
  bool lastPurchaseQualifies = false;

  List<SwimmingMembershipOffer> get offers =>
      List.unmodifiable(_offers.reversed);
  List<PurchasedWorkout> get purchasedWorkouts =>
      List.unmodifiable(_purchasedWorkouts.reversed);

  /// Call this only after a payment provider confirms the order.
  /// Returns the new reward when the combined course total reaches $50.
  Future<SwimmingMembershipOffer?> recordSuccessfulPurchase({
    required String purchaseId,
    required Iterable<WorkoutExercise> purchasedItems,
    String? customerId,
  }) async {
    if (purchaseId.trim().isEmpty ||
        _recordedPurchaseIds.contains(purchaseId)) {
      for (final offer in _offers) {
        if (offer.purchaseId == purchaseId) return offer;
      }
      return null;
    }
    _recordedPurchaseIds.add(purchaseId);
    final items = purchasedItems.toList();
    final purchasedAt = DateTime.now();
    _purchasedWorkouts.addAll(
      items.map((exercise) => PurchasedWorkout(
        exercise: exercise,
        purchasedAt: purchasedAt,
      )),
    );
    exercises.addAll(items);
    generateWeeklySchedule();

    final totalAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.price,
    );
    if (totalAmount < 50) {
      notifyListeners();
      return null;
    }

    final reward = SwimmingMembershipOffer(
      purchaseId: purchaseId,
      customerId: customerId,
      totalAmount: totalAmount,
      offerStatus: 'available',
      createdAt: DateTime.now(),
    );
    _offers.add(reward);
    notifyListeners();
    return reward;
  }

  bool activateOffer(String purchaseId) {
    final index = _offers.indexWhere((offer) => offer.purchaseId == purchaseId);
    if (index < 0 || !_offers[index].canActivate) return false;

    final previous = _offers[index];
    _offers[index] = previous.activate(DateTime.now());
    notifyListeners();
    return true;
  }

  // Exercises waiting to be purchased.
  final List<WorkoutExercise> cart = [];
  // Exercises purchased by the user and shown in My Workouts.
  final List<WorkoutExercise> exercises = [];

  // Monday = 0 ... Sunday = 6. Empty days are rest days.
  final Map<int, List<WorkoutExercise>> weeklySchedule = {
    for (var day = 0; day < 7; day++) day: <WorkoutExercise>[],
  };

  bool get isLoading => false;

  static const List<String> dayKeys = [
    'monday', 'tuesday', 'wednesday', 'thursday',
    'friday', 'saturday', 'sunday',
  ];

  void generateWeeklySchedule() {
    for (var day = 0; day < 7; day++) {
      weeklySchedule[day] = [];
    }

    // Keep exercises for the same muscle group together.
    final groups = <String, List<WorkoutExercise>>{};
    for (final exercise in exercises) {
      groups.putIfAbsent(exercise.bodyPart, () => []).add(exercise);
    }

    // Five training days and two automatic rest days.
    var trainingDay = 0;
    for (final group in groups.values) {
      weeklySchedule[trainingDay]!.addAll(group);
      trainingDay = (trainingDay + 1) % 5;
    }
  }

  void moveExerciseToDay(WorkoutExercise exercise, int newDay) {
    if (newDay < 0 || newDay > 6) return;
    for (final dayExercises in weeklySchedule.values) {
      dayExercises.removeWhere((item) =>
          item.name == exercise.name && item.bodyPart == exercise.bodyPart);
    }
    weeklySchedule[newDay]!.add(exercise);
    notifyListeners();
  }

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
    for (final dayExercises in weeklySchedule.values) {
      dayExercises.removeWhere((item) =>
          item.name == exercise.name && item.bodyPart == exercise.bodyPart);
    }
    notifyListeners();
  }

  Future<void> clear() async {
    cart.clear();
    notifyListeners();
  }

  /// Pass [confirmedPurchaseId] only after the real payment provider confirms
  /// the order. Without it, this keeps the current basket-only checkout flow
  /// and does not issue promotional rewards.
  Future<int> purchaseCart({String? confirmedPurchaseId}) async {
    lastPurchaseOffer = null;
    final purchasedItems = List<WorkoutExercise>.of(cart);
    final purchasedCount = cart.length;
    lastPurchaseQualifies =
        purchasedItems.fold<int>(0, (sum, item) => sum + item.price) >= 50;
    final purchasedAt = DateTime.now();
    if (confirmedPurchaseId == null || confirmedPurchaseId.trim().isEmpty) {
      _purchasedWorkouts.addAll(
        purchasedItems.map(
          (exercise) => PurchasedWorkout(
            exercise: exercise,
            purchasedAt: purchasedAt,
          ),
        ),
      );
      exercises.addAll(cart);
    }
    cart.clear();
    generateWeeklySchedule();
    notifyListeners();

    if (confirmedPurchaseId != null &&
        confirmedPurchaseId.trim().isNotEmpty &&
        purchasedItems.isNotEmpty) {
      lastPurchaseOffer = await recordSuccessfulPurchase(
        purchaseId: confirmedPurchaseId,
        purchasedItems: purchasedItems,
      );
      notifyListeners();
    }
    return purchasedCount;
  }
}

class WorkoutBasketButton extends StatelessWidget {
  const WorkoutBasketButton({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: WorkoutPlan.instance,
    builder: (context, child) => IconButton(
      tooltip: appWord(context, 'myWorkoutPlan'),
      onPressed: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const WorkoutBasketSheet(),
      ),
      icon: Badge(
        label: Text('${WorkoutPlan.instance.cart.length}'),
        isLabelVisible: WorkoutPlan.instance.cart.isNotEmpty,
        child: Icon(
          Icons.assignment_outlined,
          color: Theme.of(context).colorScheme.onSurface,
        ),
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
      final total = exercises.fold<int>(0, (sum, item) => sum + item.price);
      final colors = Theme.of(context).colorScheme;
      return Container(
        height: MediaQuery.sizeOf(context).height * .82,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appWord(context, 'myWorkoutPlan'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        appWord(
                          context,
                          'selectedCount',
                          values: {'count': '${exercises.length}'},
                        ),
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: colors.outlineVariant),
            const SizedBox(height: 8),
            if (exercises.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: colors.onPrimaryContainer,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        appWord(context, 'emptyPlan'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return Material(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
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
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: Image(
                                  image: exercise.image,
                                  width: 62,
                                  height: 68,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      exercise.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${exercise.sets} ${appWord(context, 'sets')} × ${exercise.reps} ${appWord(context, 'reps')}',
                                      style: TextStyle(
                                        color: colors.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${exercise.price}',
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: appWord(context, 'remove'),
                                onPressed: () =>
                                    WorkoutPlan.instance.remove(exercise),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (exercises.isNotEmpty)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            appWord(context, 'total'),
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                          Text(
                            '\$$total',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final count =
                                await WorkoutPlan.instance.purchaseCart();
                            if (!context.mounted) return;
                            final plan = WorkoutPlan.instance;
                            final message = plan.lastPurchaseOffer != null
                                ? appWord(context, 'offerEarned')
                                : plan.lastPurchaseQualifies
                                ? appWord(context, 'paymentConfirmationRequired')
                                : appWord(
                                    context,
                                    'purchaseCount',
                                    values: {'count': '$count'},
                                  );
                            Navigator.pop(context);
                            messenger.showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          },
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text('${appWord(context, 'buy')} • \$$total'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: WorkoutPlan.instance.clear,
                        icon: Icon(Icons.delete_sweep_outlined, color: colors.error),
                        label: Text(
                          appWord(context, 'clearBasket'),
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
