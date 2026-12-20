import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../domain/enums.dart';

/// What the collector does next for a booking in [status].
///
/// `actionable` is false for "Waiting for customer": that is a state, not an
/// action. Returns `null` for statuses that are not on the active list.
({String label, bool actionable})? nextActionFor(BookingStatus status) =>
    switch (status) {
      BookingStatus.accepted => (label: 'Start trip', actionable: true),
      BookingStatus.inProgress => (label: 'Enter weights', actionable: true),
      BookingStatus.weighed => (
          label: 'Waiting for customer',
          actionable: false,
        ),
      _ => null,
    };

/// A label for the next step on an active pickup card. The whole card is the
/// tap target, so this chip is never a button of its own.
class NextActionChip extends StatelessWidget {
  const NextActionChip({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final next = nextActionFor(status);
    if (next == null) return const SizedBox.shrink();
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final color = next.actionable ? colors.ink : colors.inkMuted;

    return Semantics(
      label: next.actionable ? 'Next: ${next.label}' : next.label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: next.actionable ? colors.ochreSoft : colors.paperRaised,
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          border:
              Border.all(color: next.actionable ? colors.ochre : colors.rule),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              next.actionable ? Icons.arrow_forward : Icons.hourglass_empty,
              size: 16,
              color: color,
            ),
            const SizedBox(width: AppTokens.space4),
            Flexible(
              child: Text(
                next.label,
                style: AppTypography.label.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
