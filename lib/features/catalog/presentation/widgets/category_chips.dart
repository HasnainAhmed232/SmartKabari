import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';

class CategoryOption {
  const CategoryOption(this.label, this.value);
  final String label;

  /// `null` means **All**.
  final String? value;
}

const categoryOptions = [
  CategoryOption('All', null),
  CategoryOption('Paper', 'paper'),
  CategoryOption('Plastic', 'plastic'),
  CategoryOption('Metal', 'metal'),
  CategoryOption('Glass', 'glass'),
  CategoryOption('E-waste', 'e_waste'),
];

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final option in categoryOptions) ...[
            _CategoryChip(
              option: option,
              selected: option.value == selected,
              onTap: () => onSelected(option.value),
            ),
            if (option != categoryOptions.last)
              const SizedBox(width: AppTokens.space8),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final CategoryOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final foreground = selected
        ? (colors.isDark ? colors.paper : colors.paperRaised)
        : colors.ink;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          decoration: BoxDecoration(
            color: selected ? colors.moss : colors.paperRaised,
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            border: Border.all(color: selected ? colors.moss : colors.rule),
          ),
          child: Text(
            option.label,
            style: AppTypography.bodyStrong.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
