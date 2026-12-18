import 'package:flutter_test/flutter_test.dart';
import 'package:gym/data/exercises.dart';
import 'package:gym/workout_plan.dart';

void main() {
  test('bundle requires five distinct exercises', () {
    expect(BundleQuote(exercises.take(4)).discountCents, 0);
    final quote = BundleQuote(exercises.take(5));
    expect(quote.eligible, isTrue);
    expect(quote.subtotal, 35);
    expect(quote.discountCents, 350);
    expect(quote.totalCents, 3150);
    expect(BundleQuote(List.filled(5, exercises.first)).eligible, isFalse);
  });

  test('checkout records the bundle discount once', () async {
    final plan = WorkoutPlan.instance;
    plan.cart.addAll(exercises.take(5));
    await plan.purchaseCart();
    expect(plan.bundles.single.discountCents, 350);
    plan.cart.add(exercises.first);
    await plan.purchaseCart();
    expect(plan.offers, isEmpty);
  });
}
