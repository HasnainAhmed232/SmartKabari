import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/enums.dart';
import '../../../domain/models/booking.dart';
import '../application/booking_detail_providers.dart';
import 'widgets/item_ledger.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref, {
    required Future<bool> Function() action,
    required String successMessage,
  }) async {
    final ok = await action();
    if (!context.mounted) return;
    if (ok) {
      showAppSnack(context, successMessage);
      return;
    }
    final error = ref.read(bookingActionControllerProvider(bookingId)).error;
    final failure = error is AppFailure
        ? error
        : const AppFailure(
            code: 'UNKNOWN',
            message: 'Something went wrong. Please retry.',
            isRetryable: true,
          );
    if (failure.code == 'INVALID_STATE') {
      ref.invalidate(bookingDetailProvider(bookingId));
    }
    showAppSnack(context, failure.message, isError: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingDetailProvider(bookingId));
    final action = ref.watch(bookingActionControllerProvider(bookingId));

    return PaperScaffold(
      appBar: AppBar(title: const Text('Pickup details')),
      child: booking.when(
        loading: () => const LoadingBlock(),
        error: (error, _) => ErrorState(
          failure: error is AppFailure
              ? error
              : const AppFailure(
                  code: 'BOOKING',
                  message: 'We could not load this pickup.',
                  isRetryable: true,
                ),
          onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
        ),
        data: (value) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(bookingDetailProvider(bookingId));
            await ref.read(bookingDetailProvider(bookingId).future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _SlipHeader(booking: value),
              const SizedBox(height: 16),
              BookingTimeline(booking: value),
              const SizedBox(height: 16),
              WeighSlipCard(
                slipNo: value.slipNo,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ItemLedger(items: value.items),
                    const PerforatedDivider(),
                    LedgerRow(
                      label: 'Estimated total',
                      value: Money.format(value.estimatedTotalPaisa),
                    ),
                    if (value.finalTotalPaisa != null)
                      LedgerRow(
                        label: 'Final (server-calculated)',
                        value: Money.format(value.finalTotalPaisa!),
                        strong: true,
                      ),
                  ],
                ),
              ),
              if (value.notes != null && value.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                InfoNote(text: value.notes!),
              ],
              if (value.collectorId != null) ...[
                const SizedBox(height: 16),
                _CounterpartCard(booking: value),
              ],
              const SizedBox(height: 24),
              if (value.canCancel)
                SecondaryButton(
                  label: 'Cancel pickup',
                  danger: true,
                  onPressed: action.isLoading
                      ? null
                      : () async {
                          final confirmed = await showConfirmDialog(
                            context,
                            title: 'Cancel this pickup?',
                            message:
                                'The kabariwala will no longer see this request.',
                            confirmLabel: 'Cancel pickup',
                            danger: true,
                          );
                          if (!confirmed) return;
                          if (!context.mounted) return;
                          await _runAction(
                            context,
                            ref,
                            successMessage: 'Pickup cancelled.',
                            action: () => ref
                                .read(bookingActionControllerProvider(bookingId)
                                    .notifier)
                                .cancel(),
                          );
                        },
                ),
              if (value.canConfirm) ...[
                PrimaryButton(
                  label: 'Confirm & record cash payment',
                  loading: action.isLoading,
                  onPressed: action.isLoading
                      ? null
                      : () => _runAction(
                            context,
                            ref,
                            successMessage: 'Pickup confirmed.',
                            action: () => ref
                                .read(bookingActionControllerProvider(bookingId)
                                    .notifier)
                                .confirm(),
                          ),
                ),
              ],
              if (value.status == BookingStatus.completed)
                SecondaryButton(
                  label: 'View receipt',
                  onPressed: () => context.push(AppRoutes.receipt(bookingId)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlipHeader extends StatelessWidget {
  const _SlipHeader({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          booking.slipNo,
          style: AppTypography.h2.copyWith(color: colors.ink),
        ),
        const SizedBox(height: AppTokens.space8),
        Row(
          children: [
            StampChip(status: booking.status),
            const Spacer(),
            Flexible(
              child: Text(
                Dates.formatPickup(booking.pickupDate, booking.slot),
                textAlign: TextAlign.right,
                style: AppTypography.caption.copyWith(color: colors.inkSoft),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          booking.addressLine,
          style: AppTypography.bodyStrong.copyWith(color: colors.ink),
        ),
        Text(
          '${booking.area}, ${booking.city}',
          style: AppTypography.caption.copyWith(color: colors.inkSoft),
        ),
      ],
    );
  }
}

class _CounterpartCard extends StatelessWidget {
  const _CounterpartCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return Container(
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: colors.paperRaised,
        border: Border.all(color: colors.rule),
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your kabariwala',
            style: AppTypography.title.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppTokens.space8),
          LedgerRow(
            label: 'Name',
            value: booking.collectorName ?? 'Assigned',
          ),
          if (booking.collectorPhone != null)
            LedgerRow(label: 'Phone', value: booking.collectorPhone!),
        ],
      ),
    );
  }
}
