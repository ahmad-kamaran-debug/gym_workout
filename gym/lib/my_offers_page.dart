import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'workout_plan.dart';

class MyOffersPage extends StatelessWidget {
  const MyOffersPage({super.key});

  // Photo by Thomas Park on Unsplash: https://unsplash.com/photos/swimming-pool-close-up-photography-QGdRrty4054
  static const _poolImage =
      'https://images.unsplash.com/photo-1558617320-e695f0d420de?auto=format&fit=crop&w=1400&q=85';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(appWord(context, 'myOffers'))),
    body: AnimatedBuilder(
      animation: WorkoutPlan.instance,
      builder: (context, _) {
        final plan = WorkoutPlan.instance;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _bundleCard(context, plan.cartQuote),
                for (final bundle in plan.bundles)
                  Card(child: ListTile(
                    title: Text(appWord(context, 'bundleOffer')),
                    subtitle: Text('${bundle.names.join(', ')}\n${appWord(context, 'bundleDiscount')}: \$${(bundle.discountCents / 100).toStringAsFixed(2)}'),
                  )),
                const SizedBox(height: 16),
                _sectionTitle(context, 'purchasedWorkouts'),
                const SizedBox(height: 12),
                if (plan.purchasedWorkouts.isEmpty)
                  _emptyPanel(context, 'noPurchasedWorkouts')
                else
                  for (final purchased in plan.purchasedWorkouts) ...[
                    _purchasedWorkoutCard(context, purchased),
                    const SizedBox(height: 12),
                  ],
                if (plan.offers.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _sectionTitle(context, 'swimmingReward'),
                  const SizedBox(height: 12),
                  for (final offer in plan.offers) ...[
                    _offerCard(context, offer),
                    const SizedBox(height: 16),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _bundleCard(BuildContext context, BundleQuote quote) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Image.asset('assets/images/exercises/bench_press.jpg', height: 120, fit: BoxFit.cover),
      Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(appWord(context, 'bundleOffer'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(appWord(context, 'bundleSubtitle')),
          Text(appWord(context, quote.eligible ? 'available' : 'notAvailable')),
          Text('${quote.items.length}/5'),
          LinearProgressIndicator(value: (quote.items.length / 5).clamp(0.0, 1.0)),
        ],
      )),
    ]),
  );

  Widget _sectionTitle(BuildContext context, String key) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(
      appWord(context, key),
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _emptyPanel(BuildContext context, String key) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.fitness_center_outlined, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(appWord(context, key))),
          ],
        ),
      ),
    );
  }

  Widget _purchasedWorkoutCard(
    BuildContext context,
    PurchasedWorkout purchased,
  ) {
    final colors = Theme.of(context).colorScheme;
    final exercise = purchased.exercise;
    final active = purchased.isActive;
    final statusColor = active ? Colors.green : colors.error;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Opacity(
        opacity: active ? 1 : .72,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image(
                  image: exercise.image,
                  width: 88,
                  height: 96,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 7),
                    Text('${appWord(context, 'bodyPart')}: ${appBodyPart(context, exercise.bodyPart)}'),
                    const SizedBox(height: 5),
                    Text('${appWord(context, 'purchaseDate')}: ${_formatDate(context, purchased.purchasedAt)}'),
                    const SizedBox(height: 5),
                    Text('${appWord(context, 'expirationDate')}: ${_formatDate(context, purchased.expiresAt)}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          avatar: Icon(Icons.circle, size: 10, color: statusColor),
                          label: Text(appWord(context, active ? 'active' : 'expired')),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (active)
                          Text(
                            appWord(context, 'remainingDaysCount', values: {'count': '${purchased.remainingDays}'}),
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                      ],
                    ),
                    if (!active)
                      Text(
                        appWord(context, 'expiredAccessHidden'),
                        style: TextStyle(color: colors.error, fontSize: 12),
                      ),
                    TextButton.icon(
                      onPressed: () => _removeWorkout(context, purchased),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(appWord(context, 'remove')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _removeWorkout(BuildContext context, PurchasedWorkout purchased) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(appWord(dialogContext, 'remove')),
        content: Text(appWord(dialogContext, 'confirmRemoveWorkout')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(appWord(dialogContext, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(appWord(dialogContext, 'remove'))),
        ],
      ),
    );
    if (confirmed == true) WorkoutPlan.instance.removePurchasedWorkout(purchased);
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _poolBanner(context),
              const SizedBox(height: 20),
              Text(appWord(context, 'noOffersYet'), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                appWord(context, 'eligibilityRequirement'),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Text(
                appWord(context, 'proposedRewardNotice'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offerCard(BuildContext context, SwimmingMembershipOffer offer) {
    final colors = Theme.of(context).colorScheme;
    final statusText = switch (offer.status) {
      'pending' => appWord(context, 'pendingConfirmation'),
      'active' => appWord(context, 'active'),
      'expired' => appWord(context, 'expired'),
      _ => appWord(context, 'available'),
    };
    final statusColor = switch (offer.status) {
      'active' => Colors.green,
      'expired' => colors.onSurfaceVariant,
      _ => colors.primary,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _poolBanner(context),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      avatar: Icon(Icons.circle, size: 10, color: statusColor),
                      label: Text(statusText),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      '${appWord(context, 'purchaseTotal')}: \$${offer.totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _infoRow(
                  context,
                  appWord(context, 'eligibilityRequirement'),
                  '\$50+',
                  Icons.shopping_bag_outlined,
                ),
                const SizedBox(height: 10),
                _infoRow(context, appWord(context, 'activationDate'),
                    _formatDateTime(context, offer.activatedAt), Icons.play_circle_outline),
                const SizedBox(height: 10),
                _infoRow(context, appWord(context, 'expirationDate'),
                    _formatDateTime(context, offer.expiresAt), Icons.event_outlined),
                const SizedBox(height: 10),
                _infoRow(context, appWord(context, 'remainingDays'),
                    offer.activatedAt == null ? '—' : '${offer.remainingDays}',
                    Icons.hourglass_bottom_rounded),
                const SizedBox(height: 14),
                if (offer.canActivate)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _activate(context, offer),
                      icon: const Icon(Icons.pool_rounded),
                      label: Text(appWord(context, 'activateOffer')),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: const Color(0xFF08AFC5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  appWord(context, 'proposedRewardNotice'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _poolBanner(BuildContext context) => SizedBox(
    height: 210,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          _poolImage,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: Color(0xFF075F83),
            child: Icon(Icons.pool_rounded, size: 72, color: Colors.white70),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x11001325), Color(0xDD001325)],
            ),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appWord(context, 'freeSwimmingMembership'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
              const SizedBox(height: 5),
              Text(
                appWord(context, 'thirtyDaysFreeSwimming'),
                style: const TextStyle(
                  color: Color(0xFF8FF2FF),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 14,
          right: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF08AFC5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(
                '\$50+',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _infoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: TextStyle(color: colors.onSurfaceVariant))),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }

  String _formatDateTime(BuildContext context, DateTime? date) {
    if (date == null) return appWord(context, 'notActivated');
    final time = TimeOfDay.fromDateTime(date.toLocal()).format(context);
    return '${_formatDate(context, date)} $time';
  }

  String _formatDate(BuildContext context, DateTime? date) => date == null
      ? appWord(context, 'notActivated')
      : '${date.toLocal().year}/${date.toLocal().month.toString().padLeft(2, '0')}/${date.toLocal().day.toString().padLeft(2, '0')}';

  Future<void> _activate(
    BuildContext context,
    SwimmingMembershipOffer offer,
  ) async {
    final activated = WorkoutPlan.instance.activateOffer(offer.purchaseId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          appWord(
            context,
            activated ? 'offerActivated' : 'offerAlreadyActivated',
          ),
        ),
      ),
    );
  }
}
