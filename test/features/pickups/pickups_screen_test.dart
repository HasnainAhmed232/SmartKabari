import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/router/routes.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/booking.dart';
import 'package:smartkabari/domain/models/booking_item.dart';
import 'package:smartkabari/features/pickups/presentation/pickups_screen.dart';
import 'package:smartkabari/features/pickups/presentation/widgets/pickup_card.dart';

import '../../fakes/fake_repositories.dart';

Booking _booking({
  required String id,
  required String slipNo,
  required BookingStatus status,
  int? finalTotalPaisa,
}) =>
    Booking(
      id: id,
      slipNo: slipNo,
      status: status,
      addressLine: 'House 12, Street 4, G-11/3',
      area: 'G-11',
      city: 'Islamabad',
      pickupDate: DateTime(2026, 12, 11),
      slot: PickupSlot.morning,
      estimatedTotalPaisa: 115800,
      finalTotalPaisa: finalTotalPaisa,
      items: const [
        BookingItem(
          id: 'i1',
          materialId: 'm1',
          materialName: 'Newspaper',
          materialCategory: 'paper',
          estimatedGrams: 9600,
          pricePerKgPaisa: 3000,
        ),
      ],
    );

GoRouter _router() => GoRouter(
      initialLocation: AppRoutes.pickups,
      routes: [
        GoRoute(
          path: AppRoutes.pickups,
          builder: (_, __) => const PickupsScreen(),
        ),
        GoRoute(
          path: '${AppRoutes.pickups}/:bookingId',
          builder: (_, state) => Scaffold(
            body: Text('Detail ${state.pathParameters['bookingId']}'),
          ),
        ),
        GoRoute(
          path: '${AppRoutes.pickups}/:bookingId/receipt',
          builder: (_, state) => Scaffold(
            body: Text('Receipt ${state.pathParameters['bookingId']}'),
          ),
        ),
      ],
    );

Widget _app(FakeCustomerBookingRepository repository) => ProviderScope(
      overrides: [
        customerBookingRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(
        routerConfig: _router(),
      ),
    );

void _setView(Size size) {
  final view = TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .views
      .first;
  view.physicalSize = size;
  view.devicePixelRatio = 1;
}

void main() {
  setUp(() => _setView(const Size(1080, 2400)));

  tearDown(() {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('active and completed statuses land in the right tab',
      (tester) async {
    final repository = FakeCustomerBookingRepository(bookings: [
      _booking(
        id: 'b1',
        slipNo: 'SK-0001',
        status: BookingStatus.requested,
      ),
      _booking(
        id: 'b2',
        slipNo: 'SK-0002',
        status: BookingStatus.accepted,
      ),
      _booking(
        id: 'b3',
        slipNo: 'SK-0003',
        status: BookingStatus.inProgress,
      ),
      _booking(
        id: 'b4',
        slipNo: 'SK-0004',
        status: BookingStatus.weighed,
      ),
      _booking(
        id: 'b5',
        slipNo: 'SK-0005',
        status: BookingStatus.completed,
        finalTotalPaisa: 150000,
      ),
      _booking(
        id: 'b6',
        slipNo: 'SK-0006',
        status: BookingStatus.cancelled,
      ),
    ]);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.byType(PickupCard), findsNWidgets(4));
    expect(find.text('SK-0001'), findsOneWidget);
    expect(find.text('SK-0002'), findsOneWidget);
    expect(find.text('SK-0003'), findsOneWidget);
    expect(find.text('SK-0004'), findsOneWidget);
    expect(find.text('SK-0005'), findsNothing);
    expect(find.text('SK-0006'), findsNothing);
    expect(find.text('est.'), findsNWidgets(4));
    expect(find.text('View receipt'), findsNothing);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.byType(PickupCard), findsNWidgets(2));
    expect(find.text('SK-0005'), findsOneWidget);
    expect(find.text('SK-0006'), findsOneWidget);
    expect(find.text('SK-0001'), findsNothing);
    expect(find.text('Rs 1,500'), findsOneWidget);
    expect(find.text('Final total'), findsOneWidget);
    expect(find.text('View receipt'), findsOneWidget);
  });

  testWidgets('empty tabs show the exact copy', (tester) async {
    await tester.pumpWidget(_app(FakeCustomerBookingRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No pickups yet'), findsOneWidget);
    expect(find.text('Estimate your scrap to get started.'), findsOneWidget);
    expect(find.text('Estimate value'), findsOneWidget);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing completed yet'), findsOneWidget);
    expect(
      find.text('Confirmed pickups and receipts will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a card navigates to pickup detail', (tester) async {
    await tester.pumpWidget(_app(FakeCustomerBookingRepository(bookings: [
      _booking(
        id: 'b1',
        slipNo: 'SK-0001',
        status: BookingStatus.requested,
      ),
    ])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SK-0001'));
    await tester.pumpAndSettle();

    expect(find.text('Detail b1'), findsOneWidget);
  });

  testWidgets('completed card view receipt navigates to the receipt',
      (tester) async {
    await tester.pumpWidget(_app(FakeCustomerBookingRepository(bookings: [
      _booking(
        id: 'b5',
        slipNo: 'SK-0005',
        status: BookingStatus.completed,
        finalTotalPaisa: 150000,
      ),
    ])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View receipt'));
    await tester.pumpAndSettle();

    expect(find.text('Receipt b5'), findsOneWidget);
  });

  testWidgets('error state retries and loads pickups', (tester) async {
    final repository = FakeCustomerBookingRepository(bookings: [
      _booking(
        id: 'b1',
        slipNo: 'SK-0001',
        status: BookingStatus.requested,
      ),
    ])
      ..failure = const AppFailure(
        code: 'NETWORK',
        message: 'Check your connection and try again.',
        isRetryable: true,
      );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Check your connection and try again.'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(
      repository.calls.where((call) => call == 'fetchMyBookings').length,
      2,
    );
    expect(find.text('SK-0001'), findsOneWidget);
  });
}
