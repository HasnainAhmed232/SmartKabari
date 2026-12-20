import 'package:flutter/material.dart' hide Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/di/providers.dart';
import 'package:smartkabari/core/error/app_failure.dart';
import 'package:smartkabari/core/widgets/widgets.dart';
import 'package:smartkabari/domain/models/material.dart';
import 'package:smartkabari/features/catalog/presentation/catalog_screen.dart';
import 'package:smartkabari/features/catalog/presentation/widgets/material_row.dart';

import '../../fakes/fake_repositories.dart';

Material _material(
  String id,
  String name,
  String category,
  int pricePaisa, {
  String? slug,
}) =>
    Material(
      id: id,
      slug: slug ?? id,
      name: name,
      category: category,
      pricePerKgPaisa: pricePaisa,
      updatedAt: DateTime(2026, 12, 10),
    );

final _materials = [
  _material('m1', 'Newspaper', 'paper', 3000, slug: 'newspaper'),
  _material('m2', 'Cardboard', 'paper', 2200),
  _material('m3', 'Plastic bottles', 'plastic', 6000),
  _material('m4', 'Hard plastic', 'plastic', 3500),
  _material('m5', 'Aluminium', 'metal', 32000),
  _material('m6', 'Iron / steel', 'metal', 9000),
  _material('m7', 'Glass bottles', 'glass', 200),
  _material('m8', 'E-waste', 'e_waste', 15000),
];

Widget _app(FakeCatalogRepository repository) => ProviderScope(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: CatalogScreen()),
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

  testWidgets('renders all eight materials with their reference prices',
      (tester) async {
    await tester.pumpWidget(
      _app(FakeCatalogRepository(materials: _materials)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialRow), findsNWidgets(8));
    expect(find.text('Newspaper'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MaterialRow),
        matching: find.text('E-waste'),
      ),
      findsOneWidget,
    );
    final prices = tester
        .widgetList<PriceTag>(find.byType(PriceTag))
        .map((tag) => tag.pricePerKgPaisa)
        .toList();
    expect(prices, [3000, 2200, 6000, 3500, 32000, 9000, 200, 15000]);
    expect(find.textContaining('updated'), findsNWidgets(8));
  });

  testWidgets('search with no match shows the empty state and can be cleared',
      (tester) async {
    await tester.pumpWidget(
      _app(FakeCatalogRepository(materials: _materials)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('Nothing matches "zzz"'), findsOneWidget);
    expect(find.byType(MaterialRow), findsNothing);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialRow), findsNWidgets(8));
  });

  testWidgets('error state retries and calls the repository twice',
      (tester) async {
    final repository = FakeCatalogRepository(materials: _materials)
      ..failure = const AppFailure(
        code: 'NETWORK',
        message: 'Check your connection and try again.',
        isRetryable: true,
      );
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.byType(MaterialRow), findsNothing);

    repository.failure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(
      repository.calls.where((call) => call == 'fetchMaterials').length,
      2,
    );
    expect(find.byType(MaterialRow), findsNWidgets(8));
  });

  testWidgets('category chip filters the rows', (tester) async {
    await tester.pumpWidget(
      _app(FakeCatalogRepository(materials: _materials)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Metal'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialRow), findsNWidgets(2));
    expect(find.text('Aluminium'), findsOneWidget);
    expect(find.text('Iron / steel'), findsOneWidget);
    expect(find.text('Newspaper'), findsNothing);

    await tester.tap(find.text('Glass'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialRow), findsOneWidget);
    expect(find.text('Glass bottles'), findsOneWidget);
  });
}
