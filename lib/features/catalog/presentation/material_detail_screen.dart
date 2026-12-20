import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/models/material.dart';
import 'widgets/material_row.dart';

/// Loads one material for S07. Not part of the shared provider contract.
final materialDetailProvider =
    FutureProvider.autoDispose.family<Material, String>((ref, id) async {
  try {
    return await ref.watch(catalogRepositoryProvider).fetchMaterial(id);
  } on AppFailure catch (failure) {
    if (!failure.isRetryable) {
      throw AppFailure(
        code: failure.code,
        message: 'This material is no longer listed.',
        isRetryable: false,
      );
    }
    rethrow;
  } on StateError {
    throw const AppFailure(
      code: 'MATERIAL_NOT_FOUND',
      message: 'This material is no longer listed.',
      isRetryable: false,
    );
  } catch (_) {
    throw const AppFailure(
      code: 'MATERIAL',
      message: 'We could not load this material.',
      isRetryable: true,
    );
  }
});

class MaterialDetailScreen extends ConsumerWidget {
  const MaterialDetailScreen({super.key, required this.materialId});
  final String materialId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.catalog);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(materialDetailProvider(materialId));
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;

    return PaperScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => _back(context),
        ),
      ),
      child: detail.when(
        loading: () => const LoadingBlock(lines: 6),
        error: (error, _) => ErrorState(
          failure: error is AppFailure
              ? error
              : const AppFailure(
                  code: 'MATERIAL',
                  message: 'We could not load this material.',
                  isRetryable: true,
                ),
          onRetry: () => ref.invalidate(materialDetailProvider(materialId)),
        ),
        data: (material) => ListView(
          children: [
            Text(
              categoryLabel(material.category).toUpperCase(),
              style: AppTypography.label.copyWith(color: colors.ochreInk),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              material.name,
              style: AppTypography.display.copyWith(color: colors.ink),
            ),
            const SizedBox(height: AppTokens.space16),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppTokens.space4,
              children: [
                MoneyText(
                  paisa: material.pricePerKgPaisa,
                  style: MoneyStyle.hero,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space4),
                  child: Text(
                    '/kg',
                    style: AppTypography.bodyStrong
                        .copyWith(color: colors.inkSoft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Reference price · updated ${relativePriceAge(material.updatedAt)}',
              style: AppTypography.caption.copyWith(color: colors.inkMuted),
            ),
            if (material.description != null &&
                material.description!.trim().isNotEmpty) ...[
              const SizedBox(height: AppTokens.space24),
              Text(
                material.description!.trim(),
                style: AppTypography.body.copyWith(color: colors.inkSoft),
              ),
            ],
            const SizedBox(height: AppTokens.space24),
            const InfoNote(
              text:
                  'Final price is based on the weight recorded at pickup. This is a reference rate.',
            ),
            const SizedBox(height: AppTokens.space24),
            PrimaryButton(
              label: 'Add to estimate',
              onPressed: () => context.pop(material),
            ),
          ],
        ),
      ),
    );
  }
}
