import 'package:flutter/material.dart' hide Material;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/models/material.dart';
import '../../../catalog/presentation/widgets/material_row.dart';

/// Opens the shared material picker used by Estimate and Request pickup.
/// Selected rows stay visible but disabled; returns the picked material or
/// `null` when dismissed.
Future<Material?> showMaterialPickerSheet(
  BuildContext context, {
  required List<Material> materials,
  required Set<String> selectedIds,
}) {
  final colors =
      Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
  return showModalBottomSheet<Material>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusLg),
      ),
    ),
    builder: (sheetContext) => MaterialPickerSheet(
      materials: materials,
      selectedIds: selectedIds,
    ),
  );
}

class MaterialPickerSheet extends StatelessWidget {
  const MaterialPickerSheet({
    super.key,
    required this.materials,
    required this.selectedIds,
  });

  final List<Material> materials;
  final Set<String> selectedIds;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space16,
                AppTokens.space12,
                AppTokens.space8,
                AppTokens.space12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add material',
                      style: AppTypography.h2.copyWith(color: colors.ink),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const PerforatedDivider(),
            if (materials.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppTokens.space24),
                child: Text(
                  'No materials are listed yet.',
                  style: AppTypography.body.copyWith(color: colors.inkSoft),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: materials.length,
                  separatorBuilder: (_, __) =>
                      Container(height: 1, color: colors.rule),
                  itemBuilder: (context, index) {
                    final material = materials[index];
                    final selected = selectedIds.contains(material.id);
                    return _PickerRow(
                      material: material,
                      selected: selected,
                      onTap: selected
                          ? null
                          : () => Navigator.of(context).pop(material),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.material,
    required this.selected,
    required this.onTap,
  });

  final Material material;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Semantics(
      button: true,
      enabled: !selected,
      label: '${material.name}${selected ? ', already added' : ''}',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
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
                        style: AppTypography.bodyStrong.copyWith(
                          color: selected ? colors.inkMuted : colors.ink,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        categoryLabel(material.category).toUpperCase(),
                        style: AppTypography.label.copyWith(
                          color: colors.inkMuted,
                          fontSize: 11,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                PriceTag(pricePerKgPaisa: material.pricePerKgPaisa),
                const SizedBox(width: AppTokens.space12),
                if (selected)
                  Text(
                    'Added',
                    style: AppTypography.label.copyWith(
                      color: colors.inkMuted,
                      fontSize: 11,
                    ),
                  )
                else
                  Icon(Icons.add_circle_outline, color: colors.moss),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
