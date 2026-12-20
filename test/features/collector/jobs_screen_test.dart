import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/theme/app_theme.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/booking.dart';
import 'package:smartkabari/domain/models/open_job.dart';
import 'package:smartkabari/features/collector/presentation/collector_jobs_screen.dart';
import 'package:smartkabari/features/collector/presentation/widgets/job_card.dart';

import '../../fakes/fake_repositories.dart';

OpenJob _job(String id, String area, {String slip = 'SK-261206-0001'}) =>
    OpenJob(
      id: id,
      slipNo: slip,
      area: area,
      city: 'Islamabad',
      pickupDate: DateTime(2026, 12, 6),
      slot: PickupSlot.morning,
      itemCount: 3,
      totalGrams: 17000,
      estimatedTotalPaisa: 115800,
    );

/// The private side of the same booking. None of this may reach the list.
final _private = Booking(
  id: 'j1',
  slipNo: 'SK-261206-0001',
  status: BookingStatus.requested,
  addressLine: 'House 12, Street 4, G-11/3',
  area: 'G-11',
  city: 'Islamabad',
  pickupDate: DateTime(2026, 12, 6),
  slot: PickupSlot.morning,
  estimatedTotalPaisa: 115800,
  items: const [],
  customerName: 'Ayesha Khan',
  customerPhone: '03001234567',
  notes: 'Ring the bell twice',
);

Widget _app(FakeCollectorRepository repo) {
  final router = GoRouter(
    initialLocation: '/collector/jobs',
    routes: [
      GoRoute(
        path: '/collector/jobs',
        builder: (_, __) => const CollectorJobsScreen(),
      ),
      GoRoute(
        path: '/collector/jobs/:bookingId',
        builder: (_, state) =>
            Scaffold(body: Text('Detail ${state.pathParameters['bookingId']}')),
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

  testWidgets('renders header, caption and job cards', (tester) async {
    final repo = FakeCollectorRepository(
      openJobs: [_job('j1', 'G-11'), _job('j2', 'G-10', slip: 'SK-2')],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('Open pickups'), findsOneWidget);
    expect(
        find.text('No names or addresses until you accept.'), findsOneWidget);
    expect(find.byType(JobCard), findsNWidgets(2));
    expect(find.text('G-11 · Islamabad'), findsOneWidget);
    expect(find.text('3 materials · 17 kg'), findsNWidgets(2));
    expect(find.text('Rs 1,158'), findsNWidgets(2));
    expect(find.text('Sun 6 Dec · Morning'), findsNWidgets(2));
    expect(find.text('View'), findsNWidgets(2));
    expect(repo.calls, contains('fetchOpenJobs'));
  });

  testWidgets('never renders customer identity, phone, address or notes',
      (tester) async {
    final repo = FakeCollectorRepository(openJobs: [_job('j1', 'G-11')])
      ..jobs = [_private];
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .join('\n');
    for (final secret in [
      _private.customerName!,
      _private.customerPhone!,
      _private.addressLine,
      _private.notes!,
    ]) {
      expect(texts, isNot(contains(secret)));
      expect(find.textContaining(secret), findsNothing);
    }
    for (final key in ['customerName', 'customerPhone', 'addressLine']) {
      expect(find.byKey(ValueKey(key)), findsNothing);
    }
    // The screen consumes only OpenJob; it never reads collector bookings.
    expect(repo.calls, isNot(contains('fetchMyCollectorJobs')));
  });

  testWidgets('area chips filter the loaded list locally', (tester) async {
    final repo = FakeCollectorRepository(
      openJobs: [_job('j1', 'G-11'), _job('j2', 'G-10', slip: 'SK-2')],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    final fetches = repo.calls.length;

    await tester.tap(find.widgetWithText(ChoiceChip, 'G-10'));
    await tester.pumpAndSettle();
    expect(find.byType(JobCard), findsOneWidget);
    expect(find.text('G-10 · Islamabad'), findsOneWidget);
    expect(find.text('G-11 · Islamabad'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.byType(JobCard), findsNWidgets(2));
    expect(repo.calls.length, fetches, reason: 'filtering is local');
  });

  testWidgets('empty list shows the empty state', (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No open pickups right now'), findsOneWidget);
    expect(
      find.text('Pull to refresh or check again in a few minutes.'),
      findsOneWidget,
    );
  });

  testWidgets('error shows ErrorState and retry refetches', (tester) async {
    final repo = FakeCollectorRepository(openJobs: [_job('j1', 'G-11')])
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
    expect(find.byType(JobCard), findsOneWidget);
  });

  testWidgets('tapping a card opens the job detail route', (tester) async {
    final repo = FakeCollectorRepository(openJobs: [_job('j1', 'G-11')]);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(JobCard));
    await tester.pumpAndSettle();
    expect(find.text('Detail j1'), findsOneWidget);
  });
}
