import 'package:flutter/material.dart' hide Material;

import '../../../../core/formatting/dates.dart';
import '../../../../core/formatting/money.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/models/material.dart';

/// Human label for the category wire values stored in the catalogue.
String categoryLabel(String category) => switch (category) {
      'paper' => 'Paper',
      'plastic' => 'Plastic',
      'metal' => 'Metal',
      'glass' => 'Glass',
      'e_waste' => 'E-waste',
      _ => category.isEmpty
          ? 'Other'
          : '${category[0].toUpperCase()}${category.substring(1)}',
    };

/// Short relative age such as `2 h ago`.
///
/// The shared `Dates.relativeAge` helper requested in the contract is not part
/// of `lib/core/formatting/dates.dart` yet, so the catalogue feature keeps the
/// formatting local until that contract lands.
String relativePriceAge(DateTime updatedAt, {DateTime? now}) {
  final reference = (now ?? DateTime.now()).toUtc();
  final updated = updatedAt.toUtc();
  final diff = reference.difference(updated);
  if (diff.isNegative || diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays < 30) return '${diff.inDays} d ago';
  return Dates.formatDate(updatedAt);
}

class MaterialRow extends StatelessWidget {
  const MaterialRow({
    super.key,
    required this.material,
    required this.onTap,
    this.now,
  });

  final Material material;
  final VoidCallback onTap;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final category = categoryLabel(material.category);
    final age = relativePriceAge(material.updatedAt, now: now);
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final price = PriceTag(pricePerKgPaisa: material.pricePerKgPaisa);
    final updated = Text(
      'updated $age',
      style: AppTypography.caption.copyWith(color: colors.inkMuted),
    );

    return Semantics(
      button: true,
      label:
          '${material.name}, $category, ${Money.format(material.pricePerKgPaisa)} per kg, updated $age',
      child: Container(
        decoration: BoxDecoration(
          color: colors.paperRaised,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          border: Border.all(color: colors.rule),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space12,
                vertical: AppTokens.space12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          material.name,
                          style:
                              AppTypography.title.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          category.toUpperCase(),
                          style: AppTypography.label.copyWith(
                            color: colors.inkMuted,
                            fontSize: 11,
                            letterSpacing: 1.1,
                          ),
                        ),
                        if (stacked) ...[
                          const SizedBox(height: AppTokens.space8),
                          Wrap(
                            spacing: AppTokens.space8,
                            runSpacing: AppTokens.space4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [price, updated],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!stacked) ...[
                    const SizedBox(width: AppTokens.space8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        price,
                        const SizedBox(height: AppTokens.space4),
                        updated,
                      ],
                    ),
                  ],
                  const SizedBox(width: AppTokens.space4),
                  Icon(Icons.chevron_right, color: colors.inkMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
