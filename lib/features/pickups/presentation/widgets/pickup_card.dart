import 'package:flutter/material.dart';

import '../../../../core/formatting/dates.dart';
import '../../../../core/formatting/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/models/booking.dart';

class PickupCard extends StatelessWidget {
  const PickupCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onViewReceipt,
  });

  final Booking booking;
  final VoidCallback onTap;
  final VoidCallback? onViewReceipt;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final count = booking.items.length;
    final countLabel = '$count ${count == 1 ? 'material' : 'materials'}';
    final hasFinal = booking.finalTotalPaisa != null;
    final totalPaisa = booking.finalTotalPaisa ?? booking.estimatedTotalPaisa;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final pickup = Text(
      Dates.formatPickup(booking.pickupDate, booking.slot),
      style: AppTypography.bodyStrong.copyWith(color: colors.ink),
    );
    final stamp = StampChip(status: booking.status, compact: true);
    final totalLabel = Text(
      hasFinal ? 'Final total' : 'Estimated total',
      style: AppTypography.body.copyWith(color: colors.inkSoft),
    );
    final totalValue = Column(
      crossAxisAlignment:
          stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        MoneyText(paisa: totalPaisa, style: MoneyStyle.mono),
        if (!hasFinal)
          Text(
            'est.',
            style: AppTypography.caption.copyWith(color: colors.inkMuted),
          ),
      ],
    );

    return Semantics(
      button: true,
      label:
          'Pickup ${booking.slipNo}, ${booking.status.label}, ${Dates.formatPickup(booking.pickupDate, booking.slot)}, $countLabel, '
          '${hasFinal ? 'final total' : 'estimated total'} ${Money.format(totalPaisa)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: WeighSlipCard(
          slipNo: booking.slipNo,
          footer: onViewReceipt == null
              ? null
              : Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onViewReceipt,
                    icon: const Icon(Icons.receipt_long_outlined, size: 20),
                    label: const Text('View receipt'),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.moss,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8,
                      ),
                      textStyle: AppTypography.bodyStrong,
                    ),
                  ),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (stacked) ...[
                pickup,
                const SizedBox(height: AppTokens.space8),
                stamp,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppTokens.space4),
                        child: pickup,
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    stamp,
                  ],
                ),
              const SizedBox(height: AppTokens.space8),
              Text(
                countLabel,
                style: AppTypography.body.copyWith(color: colors.inkSoft),
              ),
              const SizedBox(height: AppTokens.space8),
              if (stacked) ...[
                totalLabel,
                const SizedBox(height: AppTokens.space4),
                totalValue,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: totalLabel),
                    const SizedBox(width: AppTokens.space8),
                    totalValue,
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
