import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/widgets/widgets.dart';
import 'package:smartkabari/domain/inputs/booking_item_input.dart';
import 'package:smartkabari/domain/models/material.dart';
import 'package:smartkabari/features/estimate/presentation/estimate_screen.dart';
import 'package:smartkabari/features/estimate/presentation/widgets/estimate_line_tile.dart';
import 'package:smartkabari/features/estimate/presentation/widgets/material_picker_sheet.dart';

import '../../fakes/fake_repositories.dart';

Material _material(String id, String name, int pricePaisa) => Material(
      id: id,
      slug: id,
      name: name,
      category: 'paper',
      pricePerKgPaisa: pricePaisa,
      updatedAt: DateTime(2026, 12, 10),
    );

final _materials = [
  _material('m1', 'Newspaper', 3000),
  _material('m2', 'Cardboard', 2200),
  _material('m3', 'Plastic bottles', 6000),
  _material('m4', 'Hard plastic', 3500),
  _material('m5', 'Aluminium', 32000),
  _material('m6', 'Iron / steel', 9000),
  _material('m7', 'Glass bottles', 200),
  _material('m8', 'E-waste', 15000),
  _material('m9', 'Copper wire', 180000),
];

Widget _app({List<BookingItemInput>? initialItems}) => ProviderScope(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(
          FakeCatalogRepository(materials: _materials),
        ),
      ],
      child: MaterialApp(home: EstimateScreen(initialItems: initialItems)),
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

  testWidgets('adding and removing a line updates the total and CTA',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Build your estimate'), findsOneWidget);
    expect(find.byType(EstimateLineTile), findsNothing);
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Continue to request'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Add material'),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Add material'));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialPickerSheet), findsOneWidget);

    await tester.tap(find.text('Newspaper'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialPickerSheet), findsNothing);
    expect(find.byType(EstimateLineTile), findsOneWidget);
    expect(find.text('Newspaper'), findsOneWidget);
    expect(find.text('Rs 30'), findsNWidgets(2));
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Continue to request'),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byTooltip('Remove Newspaper'));
    await tester.pumpAndSettle();

    expect(find.byType(EstimateLineTile), findsNothing);
    expect(find.text('Build your estimate'), findsOneWidget);
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Continue to request'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('10 kg of paper at Rs 30 per kg shows Rs 300', (tester) async {
    await tester.pumpWidget(_app(
      initialItems: const [
        BookingItemInput(materialId: 'm1', grams: 10000),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Newspaper'), findsOneWidget);
    expect(find.text('Rs 300'), findsNWidgets(2));
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Continue to request'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('the ninth material is blocked with a snack', (tester) async {
    await tester.pumpWidget(_app(
      initialItems: const [
        BookingItemInput(materialId: 'm1', grams: 1000),
        BookingItemInput(materialId: 'm2', grams: 1000),
        BookingItemInput(materialId: 'm3', grams: 1000),
        BookingItemInput(materialId: 'm4', grams: 1000),
        BookingItemInput(materialId: 'm5', grams: 1000),
        BookingItemInput(materialId: 'm6', grams: 1000),
        BookingItemInput(materialId: 'm7', grams: 1000),
        BookingItemInput(materialId: 'm8', grams: 1000),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.byType(EstimateLineTile), findsNWidgets(8));

    await tester.tap(find.text('Add material'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('You can add up to 8 materials.'), findsOneWidget);
    expect(find.byType(MaterialPickerSheet), findsNothing);
  });

  testWidgets('an invalid weight shows an inline error and disables CTA',
      (tester) async {
    await tester.pumpWidget(_app(
      initialItems: const [
        BookingItemInput(materialId: 'm1', grams: 50),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Enter a weight between 0.1 and 500 kg.'), findsOneWidget);
    expect(
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, 'Continue to request'),
          )
          .onPressed,
      isNull,
    );
  });
}
