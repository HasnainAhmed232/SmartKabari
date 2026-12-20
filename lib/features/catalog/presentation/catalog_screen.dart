import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/inputs/booking_item_input.dart';
import '../../../domain/models/material.dart';
import '../application/catalog_controller.dart';
import 'widgets/category_chips.dart';
import 'widgets/material_row.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Material> _filter(List<Material> materials) {
    final query = _query.trim().toLowerCase();
    return materials.where((material) {
      final matchesCategory = _category == null ||
          material.category.toLowerCase() == _category!.toLowerCase();
      final matchesQuery = query.isEmpty ||
          material.name.toLowerCase().contains(query) ||
          material.slug.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _refresh() =>
      ref.read(catalogControllerProvider.notifier).refresh();

  Future<void> _openMaterial(Material material) async {
    final picked =
        await context.push<Material>(AppRoutes.materialDetail(material.id));
    if (picked != null && mounted) {
      context.push(
        AppRoutes.estimate,
        extra: [BookingItemInput(materialId: picked.id, grams: 1000)],
      );
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  String _categoryName(String? wire) =>
      categoryOptions.firstWhere((option) => option.value == wire).label;

  @override
  Widget build(BuildContext context) {
    final materials = ref.watch(catalogControllerProvider);

    return PaperScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            kicker: 'REFERENCE PRICES',
            title: 'Materials',
          ),
          const SizedBox(height: AppTokens.space12),
          AppTextField(
            label: 'Search',
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: AppTokens.space12),
          CategoryChips(
            selected: _category,
            onSelected: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: AppTokens.space12),
          Expanded(
            child: materials.when(
              loading: () => const _CatalogSkeleton(),
              error: (error, _) => ErrorState(
                failure: error is AppFailure
                    ? error
                    : const AppFailure(
                        code: 'CATALOG',
                        message: 'We could not load the reference prices.',
                        isRetryable: true,
                      ),
                onRetry: () => ref.invalidate(catalogControllerProvider),
              ),
              data: (all) {
                final shown = _filter(all);
                if (shown.isEmpty) {
                  if (all.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(
                            height: 320,
                            child: EmptyState(
                              icon: Icons.sell_outlined,
                              title: 'No materials listed yet',
                              message:
                                  'Reference rates will appear here once they are published.',
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  final trimmed = _query.trim();
                  final bySearch = trimmed.isNotEmpty;
                  return EmptyState(
                    icon: Icons.search,
                    title: bySearch
                        ? 'Nothing matches "$trimmed"'
                        : 'No ${_categoryName(_category)} materials listed',
                    message: 'Try a broader word, or clear the search.',
                    actionLabel: bySearch ? 'Clear search' : 'Show all',
                    onAction: bySearch
                        ? _clearSearch
                        : () => setState(() => _category = null),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: AppTokens.space24),
                    itemCount: shown.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppTokens.space8),
                    itemBuilder: (context, index) {
                      final material = shown[index];
                      return MaterialRow(
                        material: material,
                        onTap: () => _openMaterial(material),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogSkeleton extends StatelessWidget {
  const _CatalogSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
      itemBuilder: (_, __) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(
          color: colors.paperRaised,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          border: Border.all(color: colors.rule),
        ),
        child: const LoadingBlock(lines: 2),
      ),
    );
  }
}
