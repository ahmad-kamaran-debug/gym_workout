import 'package:flutter_test/flutter_test.dart';
import 'package:gym/data/exercises.dart';
import 'package:gym/workout_plan.dart';

void main() {
  test('local checkout activates an offer at 50 dollars', () async {
    final plan = WorkoutPlan.instance;
    plan.cart.addAll(List.filled(9, exercises.last));
    await plan.purchaseCart();
    expect(plan.offers, isEmpty);
    plan.cart.addAll(List.filled(10, exercises.last));
    await plan.purchaseCart();
    expect(plan.offers.single.totalAmount, 50);
    expect(plan.offers.single.status, 'active');
    expect(plan.offers.single.remainingDays, 30);
    expect(plan.offers.single.canActivate, isFalse);
  });
}
