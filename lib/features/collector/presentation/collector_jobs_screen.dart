import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/areas.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../application/open_jobs_controller.dart';
import 'widgets/job_card.dart';

class CollectorJobsScreen extends ConsumerStatefulWidget {
  const CollectorJobsScreen({super.key});

  @override
  ConsumerState<CollectorJobsScreen> createState() =>
      _CollectorJobsScreenState();
}

class _CollectorJobsScreenState extends ConsumerState<CollectorJobsScreen> {
  /// `null` means "All". Filtering is local against the loaded list.
  String? _area;

  Future<void> _refresh() =>
      ref.read(openJobsControllerProvider.notifier).refresh();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    final jobs = ref.watch(openJobsControllerProvider);

    return PaperScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(kicker: 'MARKET', title: 'Open pickups'),
          const SizedBox(height: AppTokens.space4),
          Text(
            'No names or addresses until you accept.',
            style: AppTypography.caption.copyWith(color: colors.inkSoft),
          ),
          const SizedBox(height: AppTokens.space12),
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(48),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final area in <String?>[null, ...Areas.all])
                  Padding(
                    padding: const EdgeInsets.only(right: AppTokens.space8),
                    child: ChoiceChip(
                      label: Text(area ?? 'All'),
                      selected: _area == area,
                      onSelected: (_) => setState(() => _area = area),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: jobs.when(
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [LoadingBlock(lines: 6)],
                ),
                error: (error, _) => _FullHeight(
                  child: ErrorState(
                    failure: error is AppFailure
                        ? error
                        : const AppFailure(
                            code: 'UNKNOWN',
                            message: 'We could not load open pickups.',
                            isRetryable: true,
                          ),
                    onRetry: _refresh,
                  ),
                ),
                data: (all) {
                  final visible = _area == null
                      ? all
                      : all.where((job) => job.area == _area).toList();
                  if (visible.isEmpty) {
                    return const _FullHeight(
                      child: EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'No open pickups right now',
                        message:
                            'Pull to refresh or check again in a few minutes.',
                      ),
                    );
                  }
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final job = visible[index];
                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppTokens.space12),
                        child: JobCard(
                          job: job,
                          onTap: () => context
                              .push(AppRoutes.collectorJobDetail(job.id)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps empty and error states pull-to-refreshable.
class _FullHeight extends StatelessWidget {
  const _FullHeight({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: constraints.maxHeight, child: child),
          ],
        ),
      );
}
