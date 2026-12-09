import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/theme/app_theme.dart';
import 'package:smartkabari/domain/enums.dart';
import 'package:smartkabari/domain/models/booking.dart';
import 'package:smartkabari/domain/models/booking_item.dart';
import 'package:smartkabari/features/booking/presentation/booking_detail_screen.dart';

import '../../fakes/fake_repositories.dart';

Booking _booking(BookingStatus status) => Booking(
      id: 'b1',
      slipNo: 'SK-261206-0001',
      status: status,
      addressLine: 'House 12, Street 4, G-11/3',
      area: 'G-11',
      city: 'Islamabad',
      pickupDate: DateTime(2026, 12, 6),
      slot: PickupSlot.morning,
      estimatedTotalPaisa: 115800,
      finalTotalPaisa: status == BookingStatus.completed ? 115800 : null,
      collectorId: status == BookingStatus.requested ? null : 'collector-1',
      collectorName: 'Rashid Ali',
      collectorPhone: '03211234567',
      items: const [
        BookingItem(
          id: 'i1',
          materialId: 'newspaper',
          materialName: 'Newspaper',
          materialCategory: 'paper',
          estimatedGrams: 9600,
          actualGrams: 9600,
          pricePerKgPaisa: 3000,
          lineTotalPaisa: 28800,
        ),
      ],
    );

Widget _app(FakeCustomerBookingRepository repo) {
  final router = GoRouter(
    initialLocation: '/customer/pickups/b1',
    routes: [
      GoRoute(
        path: '/customer/pickups/:bookingId',
        builder: (_, __) => const BookingDetailScreen(bookingId: 'b1'),
      ),
      GoRoute(
        path: '/customer/pickups/:bookingId/receipt',
        builder: (_, __) => const Scaffold(body: Text('Receipt screen')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      customerBookingRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
    ),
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

  testWidgets('requested pickup shows cancel but not confirm', (tester) async {
    final repo = FakeCustomerBookingRepository(
      bookings: [_booking(BookingStatus.requested)],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('SK-261206-0001'), findsWidgets);
    expect(find.text('Newspaper'), findsOneWidget);
    expect(find.text('Rs 1,158'), findsWidgets);
    expect(find.text('Cancel pickup'), findsOneWidget);
    expect(find.text('Confirm & record cash payment'), findsNothing);
    expect(find.text('View receipt'), findsNothing);
  });

  testWidgets('cancel asks for confirmation and calls the repository once',
      (tester) async {
    final repo = FakeCustomerBookingRepository(
      bookings: [_booking(BookingStatus.requested)],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel pickup'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this pickup?'), findsOneWidget);

    await tester.tap(find.text('Cancel pickup').last);
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c == 'cancelBooking:b1'), hasLength(1));
    expect(find.text('Pickup cancelled.'), findsOneWidget);
  });

  testWidgets('weighed pickup confirms cash payment once', (tester) async {
    final repo = FakeCustomerBookingRepository(
      bookings: [_booking(BookingStatus.weighed)],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('Confirm & record cash payment'), findsOneWidget);
    await tester.tap(find.text('Confirm & record cash payment'));
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c == 'confirmBooking:b1'), hasLength(1));
    expect(find.text('Pickup confirmed.'), findsOneWidget);
  });

  testWidgets('INVALID_STATE surfaces the spec message and refreshes',
      (tester) async {
    final repo = FakeCustomerBookingRepository(
      bookings: [_booking(BookingStatus.weighed)],
    )..failure = const AppFailure(
        code: 'INVALID_STATE',
        message: 'This pickup has already moved to another state.',
        isRetryable: false,
      );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm & record cash payment'));
    await tester.pumpAndSettle();

    expect(
      find.text('This pickup has already moved to another state.'),
      findsOneWidget,
    );
    expect(repo.calls, contains('watchBooking:b1'));
  });

  testWidgets('completed pickup offers the receipt', (tester) async {
    final repo = FakeCustomerBookingRepository(
      bookings: [_booking(BookingStatus.completed)],
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('View receipt'), findsOneWidget);
    expect(find.text('Final (server-calculated)'), findsOneWidget);

    await tester.tap(find.text('View receipt'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt screen'), findsOneWidget);
  });
}
