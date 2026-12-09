import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/material.dart';
import '../application/home_controller.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(homeMaterialsProvider);
    ref.invalidate(homeBookingsProvider);
    await Future.wait([
      ref.read(homeMaterialsProvider.future),
      ref.read(homeBookingsProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final materials = ref.watch(homeMaterialsProvider);
    final bookings = ref.watch(homeBookingsProvider);

    return PaperScaffold(
      child: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: profile.when(
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 240), LoadingBlock()],
          ),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 320,
                child: ErrorState(
                  failure: error is AppFailure
                      ? error
                      : const AppFailure(
                          code: 'PROFILE',
                          message: 'We could not load your account.',
                          isRetryable: true,
                        ),
                  onRetry: () =>
                      ref.read(authControllerProvider.notifier).refresh(),
                ),
              ),
            ],
          ),
          data: (user) {
            if (user == null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 320,
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Please sign in',
                      message: 'Your pickup ledger appears after signing in.',
                    ),
                  ),
                ],
              );
            }
            final firstName = user.fullName.trim().split(RegExp(r'\s+')).first;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SectionHeader(
                  kicker: 'SMARTKABARI',
                  title: 'Assalam-o-Alaikum, $firstName',
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  kicker: "TODAY'S RATES",
                  title: 'What your scrap is worth',
                  actionLabel: 'See all',
                  onAction: () => context.go(AppRoutes.catalog),
                ),
                const SizedBox(height: 8),
                _PriceStrip(materials: materials, ref: ref),
                const SizedBox(height: 24),
                const SectionHeader(
                    kicker: 'ACTIVE PICKUP', title: 'In progress'),
                const SizedBox(height: 8),
                _ActivePickup(bookings: bookings, ref: ref),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Estimate value',
                  onPressed: () => context.push(AppRoutes.estimate),
                ),
                const SizedBox(height: 8),
                SecondaryButton(
                  label: 'Book a pickup',
                  onPressed: () => context.push(AppRoutes.request),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go(AppRoutes.catalog),
                  child: const Text('See all rates'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PriceStrip extends StatelessWidget {
  const _PriceStrip({required this.materials, required this.ref});
  final AsyncValue<List<Material>> materials;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) => materials.when(
        loading: () =>
            const SizedBox(height: 76, child: LoadingBlock(lines: 1)),
        error: (error, _) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text("We couldn't load today's rates.")),
              TextButton(
                onPressed: () => ref.invalidate(homeMaterialsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (items) {
          final shown = items.take(4).toList();
          if (shown.isEmpty) {
            return const InfoNote(
              text: 'No reference prices are available yet.',
              icon: Icons.sell_outlined,
            );
          }
          return SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: shown.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final material = shown[index];
                return InkWell(
                  onTap: () =>
                      context.push(AppRoutes.materialDetail(material.id)),
                  child: Container(
                    width: 136,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: Theme.of(context).colorScheme.outline),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            material.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PriceTag(pricePerKgPaisa: material.pricePerKgPaisa),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
}

class _ActivePickup extends StatelessWidget {
  const _ActivePickup({required this.bookings, required this.ref});
  final AsyncValue<List<Booking>> bookings;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) => bookings.when(
        loading: () =>
            const SizedBox(height: 72, child: LoadingBlock(lines: 1)),
        error: (error, _) => const InfoNote(
          text: 'We could not load your pickups. Pull down to retry.',
          icon: Icons.cloud_off,
        ),
        data: (items) {
          final active = items.where((booking) => booking.isActive).toList();
          if (active.isEmpty) {
            return const InfoNote(
              text: 'No active pickup. Estimate your scrap to get started.',
            );
          }
          final booking = active.first;
          return InkWell(
            onTap: () => context.push(AppRoutes.pickupDetail(booking.id)),
            child: WeighSlipCard(
              slipNo: booking.slipNo,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StampChip(status: booking.status, compact: true),
                      const Spacer(),
                      Text(
                          Dates.formatPickup(booking.pickupDate, booking.slot)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${booking.items.length} materials · ${booking.area}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Estimated'),
                      const Spacer(),
                      MoneyText(
                        paisa: booking.estimatedTotalPaisa,
                        style: MoneyStyle.mono,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}
