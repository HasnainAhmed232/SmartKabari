import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/core/validators/validators.dart';

void main() {
  group('phone', () {
    test('accepts local and international Pakistani numbers', () {
      expect(Validators.phone('03001234567'), isTrue);
      expect(Validators.phone('+923001234567'), isTrue);
      expect(Validators.phone(' 03001234567 '), isTrue);
    });

    test('rejects missing prefixes and punctuation', () {
      expect(Validators.phone('3001234567'), isFalse);
      expect(Validators.phone('0300-1234567'), isFalse);
      expect(Validators.phone('0300123456'), isFalse);
      expect(Validators.phone(''), isFalse);
    });
  });

  test('name is 2 to 80 characters', () {
    expect(Validators.name('Ayesha Khan'), isTrue);
    expect(Validators.name('A'), isFalse);
    expect(Validators.name('  '), isFalse);
    expect(Validators.name('a' * 81), isFalse);
  });

  test('address is 10 to 160 characters', () {
    expect(Validators.address('House 12, G-11/3'), isTrue);
    expect(Validators.address('Too short'), isFalse);
    expect(Validators.address('a' * 161), isFalse);
    expect(Validators.address(null), isFalse);
  });

  test('notes allow null but cap at 300 characters', () {
    expect(Validators.notes(null), isTrue);
    expect(Validators.notes(''), isTrue);
    expect(Validators.notes('a' * 300), isTrue);
    expect(Validators.notes('a' * 301), isFalse);
  });

  test('grams stay inside 100 g to 500 kg', () {
    expect(Validators.grams(100), isTrue);
    expect(Validators.grams(500000), isTrue);
    expect(Validators.grams(99), isFalse);
    expect(Validators.grams(500001), isFalse);
  });

  test('required, email and password messages', () {
    expect(Validators.requiredText(null), 'This field is required.');
    expect(Validators.requiredText('  ', label: 'Address'),
        'Address is required.');
    expect(Validators.requiredText('ok'), isNull);
    expect(Validators.email('ayesha@example.com'), isNull);
    expect(Validators.email('not-an-email'), 'Enter a valid email.');
    expect(Validators.password('short'), 'Use at least 8 characters.');
    expect(Validators.password('long-enough'), isNull);
  });
}
