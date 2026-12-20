import 'package:flutter/material.dart';

import '../../../../core/formatting/weight.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';

class SummaryBlock extends StatelessWidget {
  const SummaryBlock({
    super.key,
    required this.itemCount,
    required this.totalGrams,
    required this.estimatePaisa,
  });

  final int itemCount;
  final int totalGrams;
  final int estimatePaisa;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return Container(
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: colors.paperRaised,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        border: Border.all(color: colors.rule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SUMMARY',
            style: AppTypography.label.copyWith(color: colors.ochreInk),
          ),
          const SizedBox(height: AppTokens.space8),
          if (stacked) ...[
            _SummaryLine(label: 'Materials', value: '$itemCount'),
            _SummaryLine(
              label: 'Total weight',
              value: Weight.formatGrams(totalGrams),
            ),
          ] else ...[
            LedgerRow(label: 'Materials', value: '$itemCount'),
            LedgerRow(
              label: 'Total weight',
              value: Weight.formatGrams(totalGrams),
            ),
          ],
          const SizedBox(height: AppTokens.space12),
          Text(
            'Estimated value',
            style: AppTypography.caption.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppTokens.space4),
          MoneyText(paisa: estimatePaisa, style: MoneyStyle.hero),
          const SizedBox(height: AppTokens.space12),
          const InfoNote(
            text:
                'The final amount is calculated from the weights recorded at pickup.',
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.body.copyWith(color: colors.inkSoft),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            value,
            style: AppTypography.bodyStrong.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}
