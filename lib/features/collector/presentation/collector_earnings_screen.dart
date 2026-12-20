import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/models/collector_earnings.dart';
import '../application/earnings_controller.dart';

class CollectorEarningsScreen extends ConsumerWidget {
  const CollectorEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnings = ref.watch(earningsControllerProvider);
    Future<void> refresh() =>
        ref.read(earningsControllerProvider.notifier).refresh();

    return PaperScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(kicker: 'LEDGER', title: 'Earnings'),
          const SizedBox(height: AppTokens.space12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: refresh,
              child: earnings.when(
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
                            message: 'We could not load your earnings.',
                            isRetryable: true,
                          ),
                    onRetry: refresh,
                  ),
                ),
                data: (value) {
                  if (value.entries.isEmpty) {
                    return const _FullHeight(
                      child: EmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'No earnings yet',
                        message: 'Earnings appear here after a customer '
                            'confirms a pickup.',
                      ),
                    );
                  }
                  return _Ledger(earnings: value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({required this.earnings});

  final CollectorEarnings earnings;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Semantics(
          label: 'Total earnings ${Money.format(earnings.totalPaisa)}',
          excludeSemantics: true,
          child: MoneyText(
            paisa: earnings.totalPaisa,
            style: MoneyStyle.hero,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          '${earnings.jobsCount} completed pickups',
          style: AppTypography.caption.copyWith(color: colors.inkSoft),
        ),
        const SizedBox(height: AppTokens.space16),
        const PerforatedDivider(),
        const SizedBox(height: AppTokens.space8),
        for (final entry in earnings.entries)
          LedgerRow(
            label: '${entry.slipNo} · ${Dates.formatDate(entry.paidAt)}',
            value: Money.format(entry.amountPaisa),
            strong: true,
          ),
      ],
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
