import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/weight.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/enums.dart';
import '../../../domain/models/booking.dart';
import '../application/weigh_controller.dart';
import 'widgets/weight_line.dart';

/// Start the trip, record the actual weight of every booked material, and
/// show the final total exactly as the server returns it.
///
/// No total is ever computed here, no amount is ever sent, and the status is
/// never changed locally: every action re-reads the booking.
class CollectorWeighScreen extends ConsumerStatefulWidget {
  const CollectorWeighScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<CollectorWeighScreen> createState() =>
      _CollectorWeighScreenState();
}

class _CollectorWeighScreenState extends ConsumerState<CollectorWeighScreen> {
  /// Grams per material id for the form. Filled from the booking the first
  /// time it is shown in `inProgress`.
  final _grams = <String, int>{};
  bool _starting = false;
  bool _submitting = false;
  AppFailure? _failure;

  /// The integer `submitWeights` returned. Displayed as is.
  int? _serverTotalPaisa;

  WeighController get _controller =>
      ref.read(weighControllerProvider(widget.bookingId).notifier);

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.collectorActive);
    }
  }

  Future<void> _refresh() async {
    setState(() => _failure = null);
    await _controller.refresh();
  }

  Future<void> _startTrip() async {
    setState(() {
      _starting = true;
      _failure = null;
    });
    try {
      await _controller.startTrip();
    } on AppFailure catch (f) {
      if (mounted) setState(() => _failure = f);
    } catch (_) {
      if (mounted) setState(() => _failure = _unknown);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _submitWeights(Booking booking) async {
    final map = <String, int>{
      for (final item in booking.items)
        item.materialId: _grams[item.materialId]!,
    };
    if (map.length != booking.items.length) return; // programmer guard

    setState(() {
      _submitting = true;
      _failure = null;
    });
    try {
      final total = await _controller.submitWeights(map);
      if (mounted) setState(() => _serverTotalPaisa = total);
    } on AppFailure catch (f) {
      if (mounted) setState(() => _failure = f);
    } catch (_) {
      if (mounted) setState(() => _failure = _unknown);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  static const _unknown = AppFailure(
    code: 'UNKNOWN',
    message: 'Something went wrong. Please retry.',
    isRetryable: true,
  );

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(weighControllerProvider(widget.bookingId));

    return PaperScaffold(
      appBar: AppBar(title: const Text('Weigh pickup')),
      child: booking.when(
        loading: () => const LoadingBlock(lines: 6),
        error: (error, _) => ErrorState(
          failure: error is AppFailure
              ? error
              : const AppFailure(
                  code: 'UNKNOWN',
                  message: 'We could not load this pickup.',
                  isRetryable: true,
                ),
          onRetry: _refresh,
        ),
        data: (value) {
          if (value == null) {
            return EmptyState(
              icon: Icons.lock_outline,
              title: 'This pickup is not assigned to you.',
              message: 'Only the kabariwala who accepted it can record '
                  'weights.',
              actionLabel: 'Back',
              onAction: _back,
            );
          }
          return switch (value.status) {
            BookingStatus.accepted ||
            BookingStatus.inProgress ||
            BookingStatus.weighed =>
              _buildBody(value),
            _ => EmptyState(
                icon: Icons.scale_outlined,
                title: 'This pickup is not ready for weighing',
                message: value.status.label,
                actionLabel: 'Back',
                onAction: _back,
              ),
          };
        },
      ),
    );
  }

  Widget _buildBody(Booking booking) {
    final status = booking.status;
    if (status == BookingStatus.inProgress) {
      for (final item in booking.items) {
        _grams.putIfAbsent(
          item.materialId,
          () => item.actualGrams ?? item.estimatedGrams,
        );
      }
    }
    final total = _serverTotalPaisa ?? booking.finalTotalPaisa;
    final failure = _failure;

    return ListView(
      children: [
        _Header(booking: booking),
        const SizedBox(height: AppTokens.space16),
        if (status == BookingStatus.weighed)
          const InfoNote(text: 'Waiting for the customer to confirm.')
        else
          const InfoNote(
            text: 'Record the weight for every material, including items the '
                'customer did not hand over. Enter 0 for those.',
          ),
        const SizedBox(height: AppTokens.space16),
        Text(
          'ITEMS',
          style: AppTypography.label.copyWith(color: _colors(context).inkSoft),
        ),
        const SizedBox(height: AppTokens.space4),
        for (final item in booking.items)
          switch (status) {
            BookingStatus.inProgress => WeightLine(
                key: ValueKey('weight-${item.materialId}'),
                item: item,
                grams: _grams[item.materialId]!,
                onChanged: (grams) => _grams[item.materialId] = grams,
              ),
            BookingStatus.weighed => WeightLine.recorded(item: item),
            _ => LedgerRow(
                label: item.materialName,
                value: 'Est. ${Weight.formatGrams(item.estimatedGrams)}',
              ),
          },
        const SizedBox(height: AppTokens.space16),
        if (status == BookingStatus.weighed && total != null)
          _FinalTotal(paisa: total)
        else if (status == BookingStatus.inProgress)
          Text(
            'Final amount is calculated after you record weights.',
            style: AppTypography.caption.copyWith(
              color: _colors(context).inkSoft,
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: AppTokens.space16),
          Semantics(
            liveRegion: true,
            child: Text(
              _messageFor(failure),
              style: AppTypography.bodyStrong.copyWith(
                color: _colors(context).rust,
              ),
            ),
          ),
          if (failure.code == 'INVALID_STATE') ...[
            const SizedBox(height: AppTokens.space12),
            SecondaryButton(
              label: 'Refresh',
              icon: Icons.refresh,
              onPressed: _refresh,
            ),
          ],
        ],
        const SizedBox(height: AppTokens.space24),
        if (status == BookingStatus.accepted)
          PrimaryButton(
            label: 'Start trip',
            icon: Icons.local_shipping_outlined,
            loading: _starting,
            onPressed: _starting ? null : _startTrip,
          )
        else if (status == BookingStatus.inProgress)
          PrimaryButton(
            label: 'Record weights',
            icon: Icons.scale_outlined,
            loading: _submitting,
            onPressed: _submitting ? null : () => _submitWeights(booking),
          ),
        const SizedBox(height: AppTokens.space16),
      ],
    );
  }

  static String _messageFor(AppFailure f) => switch (f.code) {
        'INVALID_QUANTITY' => 'Weights must be between 0 and 500 kg.',
        'INVALID_STATE' => 'This pickup already moved on.',
        'NOT_PARTICIPANT' => "You don't have access to this pickup.",
        'COLLECTOR_NOT_ACTIVE' => 'Your account is not active yet.',
        _ => f.message,
      };
}

KraftColors _colors(BuildContext context) =>
    Theme.of(context).extension<KraftColors>() ?? KraftColors.light;

/// Slip, status and — now that the booking links both parties — the
/// customer's first name, phone and full address.
class _Header extends StatelessWidget {
  const _Header({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    final firstName = booking.customerName?.trim().split(RegExp(r'\s+')).first;
    final phone = booking.customerPhone;

    return WeighSlipCard(
      slipNo: booking.slipNo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StampChip(status: booking.status),
          const SizedBox(height: AppTokens.space16),
          if (firstName != null && firstName.isNotEmpty)
            Text(
              firstName,
              style: AppTypography.title.copyWith(color: colors.ink),
            ),
          if (phone != null)
            Semantics(
              label: 'Customer phone $phone',
              excludeSemantics: true,
              child: Text(
                phone,
                style: AppTypography.money.copyWith(color: colors.ink),
              ),
            ),
          const SizedBox(height: AppTokens.space8),
          Text(
            booking.addressLine,
            style: AppTypography.body.copyWith(color: colors.ink),
          ),
          Text(
            '${booking.area} · ${booking.city}',
            style: AppTypography.body.copyWith(color: colors.inkSoft),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            Dates.formatPickup(booking.pickupDate, booking.slot),
            style: AppTypography.body.copyWith(color: colors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _FinalTotal extends StatelessWidget {
  const _FinalTotal({required this.paisa});

  final int paisa;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PerforatedDivider(),
        const SizedBox(height: AppTokens.space12),
        Text(
          'Final total',
          style: AppTypography.label.copyWith(color: colors.ochreInk),
        ),
        const SizedBox(height: AppTokens.space4),
        MoneyText(paisa: paisa, style: MoneyStyle.hero),
        const SizedBox(height: AppTokens.space4),
        Text(
          'Final total is calculated by SmartKabari from the booking price.',
          style: AppTypography.caption.copyWith(color: colors.inkSoft),
        ),
      ],
    );
  }
}
