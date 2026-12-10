import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/formatting/dates.dart';
import 'package:smartkabari/core/formatting/money.dart';
import 'package:smartkabari/core/formatting/weight.dart';
import 'package:smartkabari/core/pricing/estimate.dart';
import 'package:smartkabari/core/config/slots.dart';
import 'package:smartkabari/domain/inputs/booking_item_input.dart';

void main() {
  group('Money.format', () {
    test('formats the master spec vectors', () {
      expect(Money.format(0), 'Rs 0');
      expect(Money.format(3000), 'Rs 30');
      expect(Money.format(124000), 'Rs 1,240');
      expect(Money.format(115800), 'Rs 1,158');
      expect(Money.format(3750), 'Rs 37.50');
      expect(Money.format(100000000), 'Rs 1,000,000');
      // Exactly three rupee digits must not gain a leading comma.
      expect(Money.format(15000), 'Rs 150');
      expect(Money.format(99900), 'Rs 999');
      expect(Money.format(100000), 'Rs 1,000');
    });

    test('keeps cents and negative signs', () {
      expect(Money.format(101), 'Rs 1.01');
      expect(Money.format(-124050), '-Rs 1,240.50');
      expect(Money.formatPlain(124050), '1,240.50');
      expect(Money.formatPlain(0), '0');
    });
  });

  group('Weight', () {
    test('formats grams using the master vectors', () {
      expect(Weight.formatGrams(0), '0 kg');
      expect(Weight.formatGrams(500), '0.5 kg');
      expect(Weight.formatGrams(9600), '9.6 kg');
      expect(Weight.formatGrams(17000), '17 kg');
    });

    test('parses kilograms as grams', () {
      expect(Weight.parseKg('10'), 10000);
      expect(Weight.parseKg('9.6'), 9600);
      expect(Weight.parseKg('0.333'), 333);
      expect(Weight.parseKg(''), isNull);
      expect(Weight.parseKg('abc'), isNull);
      expect(Weight.parseKg('-1'), isNull);
      expect(Weight.parseKg('1.2345'), isNull);
    });
  });

  group('Pricing', () {
    test('rounds line totals half up', () {
      expect(Pricing.lineTotalPaisa(10000, 3000), 30000);
      expect(Pricing.lineTotalPaisa(9600, 3000), 28800);
      expect(Pricing.lineTotalPaisa(1800, 32000), 57600);
      expect(Pricing.lineTotalPaisa(100, 5000), 500);
      expect(Pricing.lineTotalPaisa(1, 500), 1);
    });

    test('sums the demo estimate', () {
      const items = [
        BookingItemInput(materialId: 'newspaper', grams: 10000),
        BookingItemInput(materialId: 'plastic-bottles', grams: 5000),
        BookingItemInput(materialId: 'aluminium', grams: 2000),
      ];
      expect(
        Pricing.totalPaisa(items, const {
          'newspaper': 3000,
          'plastic-bottles': 6000,
          'aluminium': 32000,
        }),
        124000,
      );
    });

    test('sums the weighed total', () {
      const items = [
        BookingItemInput(materialId: 'newspaper', grams: 9600),
        BookingItemInput(materialId: 'plastic-bottles', grams: 4900),
        BookingItemInput(materialId: 'aluminium', grams: 1800),
      ];
      expect(
        Pricing.totalPaisa(items, const {
          'newspaper': 3000,
          'plastic-bottles': 6000,
          'aluminium': 32000,
        }),
        115800,
      );
    });
  });

  group('Dates and slots', () {
    test('formats pickup with the middle dot separator', () {
      expect(
        Dates.formatPickup(DateTime(2026, 12, 6), PickupSlot.morning),
        'Sun 6 Dec · Morning',
      );
      expect(Slots.labelFor('afternoon'), 'Afternoon');
      expect(Slots.labelFor('unknown'), 'unknown');
    });

    test('maps wire values to labels', () {
      expect(PickupSlot.fromWire('evening').label, 'Evening · 3 pm – 6 pm');
      expect(PickupSlot.tryFromWire('night'), isNull);
      expect(() => PickupSlot.fromWire('night'), throwsFormatException);
    });
  });
}
