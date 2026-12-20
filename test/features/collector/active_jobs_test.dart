import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/theme/app_theme.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/booking.dart';
import 'package:smartkabari/features/collector/presentation/collector_active_jobs_screen.dart';
import 'package:smartkabari/features/collector/presentation/widgets/next_action_chip.dart';

import '../../fakes/fake_repositories.dart';

Booking _booking(
  String id,
  BookingStatus status, {
  String area = 'G-11',
  int? finalTotalPaisa,
}) =>
    Booking(
      id: id,
      slipNo: 'SK-$id',
      status: status,
      addressLine: 'House 12, Street 4, G-11/3',
      area: area,
      city: 'Islamabad',
      pickupDate: DateTime(2026, 12, 6),
      slot: PickupSlot.morning,
      estimatedTotalPaisa: 124000,
      finalTotalPaisa: finalTotalPaisa,
      items: const [],
      customerName: 'Ayesha Khan',
      customerPhone: '03001234567',
    );

Widget _app(FakeCollectorRepository repo) {
  final router = GoRouter(
    initialLocation: '/collector/active',
    routes: [
      GoRoute(
        path: '/collector/active',
        builder: (_, __) => const CollectorActiveJobsScreen(),
      ),
      GoRoute(
        path: '/collector/active/:bookingId',
        builder: (_, state) =>
            Scaffold(body: Text('Weigh ${state.pathParameters['bookingId']}')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [collectorRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  );
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 1;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  test('status maps to the next action', () {
    expect(nextActionFor(BookingStatus.accepted),
        (label: 'Start trip', actionable: true));
    expect(nextActionFor(BookingStatus.inProgress),
        (label: 'Enter weights', actionable: true));
    expect(nextActionFor(BookingStatus.weighed),
        (label: 'Waiting for customer', actionable: false));
    expect(nextActionFor(BookingStatus.requested), isNull);
    expect(nextActionFor(BookingStatus.completed), isNull);
    expect(nextActionFor(BookingStatus.cancelled), isNull);
  });

  testWidgets('shows active jobs with stamp and next action only',
      (tester) async {
    final repo = FakeCollectorRepository(jobs: [
      _booking('a', BookingStatus.accepted),
      _booking('b', BookingStatus.inProgress),
      _booking('c', BookingStatus.weighed, finalTotalPaisa: 115800),
      _booking('d', BookingStatus.completed, finalTotalPaisa: 99900),
      _booking('e', BookingStatus.cancelled),
    ]);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(repo.calls, contains('fetchMyCollectorJobs'));
    expect(find.text('Active pickups'), findsOneWidget);
    expect(find.text('SK-a'), findsOneWidget);
    expect(find.text('SK-b'), findsOneWidget);
    expect(find.text('SK-c'), findsOneWidget);
    expect(find.text('SK-d'), findsNothing);
    expect(find.text('SK-e'), findsNothing);
    expect(find.text('COMPLETED'), findsNothing);
    expect(find.text('CANCELLED'), findsNothing);

    expect(find.text('ACCEPTED'), findsOneWidget);
    expect(find.text('IN PROGRESS'), findsOneWidget);
    expect(find.text('WEIGHED'), findsOneWidget);
    expect(find.text('Start trip'), findsOneWidget);
    expect(find.text('Enter weights'), findsOneWidget);
    expect(find.text('Waiting for customer'), findsOneWidget);

    // Estimate until a final total exists, then the server's final total.
    expect(find.text('Rs 1,240'), findsNWidgets(2));
    expect(find.text('Rs 1,158'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
  });

  testWidgets('"Waiting for customer" is a state, not a button',
      (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository(
        jobs: [_booking('c', BookingStatus.weighed, finalTotalPaisa: 1)])));
    await tester.pumpAndSettle();

    final chip = find.byType(NextActionChip);
    expect(
      find.descendant(of: chip, matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(
      find.descendant(of: chip, matching: find.byType(GestureDetector)),
      findsNothing,
    );
  });

  testWidgets('tapping a card opens the weigh screen', (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository(
        jobs: [_booking('a', BookingStatus.accepted)])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SK-a'));
    await tester.pumpAndSettle();
    expect(find.text('Weigh a'), findsOneWidget);
  });

  testWidgets('empty state when nothing is active', (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository(
        jobs: [_booking('d', BookingStatus.completed)])));
    await tester.pumpAndSettle();

    expect(find.text('No active pickups'), findsOneWidget);
    expect(find.text('Accepted pickups will appear here.'), findsOneWidget);
  });

  testWidgets('error state retries', (tester) async {
    final repo =
        FakeCollectorRepository(jobs: [_booking('a', BookingStatus.accepted)])
          ..failure = const AppFailure(
            code: 'NETWORK',
            message: 'Check your connection and try again.',
            isRetryable: true,
          );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('Check your connection and try again.'), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('SK-a'), findsOneWidget);
  });

  testWidgets('a job confirmed by the customer leaves the list on refresh',
      (tester) async {
    final repo = FakeCollectorRepository(
        jobs: [_booking('c', BookingStatus.weighed, finalTotalPaisa: 115800)]);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    expect(find.text('SK-c'), findsOneWidget);

    repo.jobs = [_booking('c', BookingStatus.completed)];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('SK-c'), findsNothing);
    expect(find.text('No active pickups'), findsOneWidget);
  });
}
