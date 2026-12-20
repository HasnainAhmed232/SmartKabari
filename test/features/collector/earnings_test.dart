import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/theme/app_theme.dart';
import 'package:smartkabari/domain/models/collector_earnings.dart';
import 'package:smartkabari/features/collector/presentation/collector_earnings_screen.dart';

import '../../fakes/fake_repositories.dart';

final _entries = [
  EarningsEntry(
    slipNo: 'SK-261206-0001',
    amountPaisa: 115800,
    paidAt: DateTime(2026, 12, 6),
  ),
  EarningsEntry(
    slipNo: 'SK-261207-0002',
    amountPaisa: 42050,
    paidAt: DateTime(2026, 12, 7),
  ),
];

Widget _app(FakeCollectorRepository repo) => ProviderScope(
      overrides: [collectorRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const CollectorEarningsScreen(),
      ),
    );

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

  testWidgets('total equals the sum of the visible entries', (tester) async {
    final earnings = CollectorEarnings(totalPaisa: 157850, entries: _entries);
    final repo = FakeCollectorRepository(earnings: earnings);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(repo.calls, ['fetchMyEarnings']);
    expect(find.text('Earnings'), findsOneWidget);
    expect(
      earnings.entries.fold<int>(0, (sum, e) => sum + e.amountPaisa),
      earnings.totalPaisa,
    );
    expect(find.text('Rs 1,578.50'), findsOneWidget);
    expect(find.text('2 completed pickups'), findsOneWidget);
  });

  testWidgets('each entry renders slip, date and amount', (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository(
        earnings: CollectorEarnings(totalPaisa: 157850, entries: _entries))));
    await tester.pumpAndSettle();

    expect(find.text('SK-261206-0001 · 6 Dec 2026'), findsOneWidget);
    expect(find.text('SK-261207-0002 · 7 Dec 2026'), findsOneWidget);
    expect(find.text('Rs 1,158'), findsOneWidget);
    expect(find.text('Rs 420.50'), findsOneWidget);
  });

  testWidgets('empty state when nothing is earned yet', (tester) async {
    await tester.pumpWidget(_app(FakeCollectorRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No earnings yet'), findsOneWidget);
    expect(
      find.text('Earnings appear here after a customer confirms a pickup.'),
      findsOneWidget,
    );
  });

  testWidgets('error state retries', (tester) async {
    final repo = FakeCollectorRepository(
        earnings: CollectorEarnings(totalPaisa: 157850, entries: _entries))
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
    expect(find.text('Rs 1,578.50'), findsOneWidget);
  });
}
