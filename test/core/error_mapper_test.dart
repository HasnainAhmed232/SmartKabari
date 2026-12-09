import 'package:flutter_test/flutter_test.dart';
import 'package:smartkabari/data/supabase/error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps business codes to the spec messages', () {
    expect(
      mapError(const PostgrestException(message: 'BOOKING_ALREADY_TAKEN'))
          .message,
      'Another kabariwala accepted this pickup first.',
    );
    expect(
      mapError(const PostgrestException(message: 'INVALID_STATE')).message,
      'This pickup has already moved on. Refresh to see the latest status.',
    );
    expect(
      mapError(const PostgrestException(message: 'NOT_PARTICIPANT')).message,
      "You don't have access to this pickup.",
    );
    expect(
      mapError(const PostgrestException(message: 'COLLECTOR_NOT_ACTIVE'))
          .message,
      'Your collector account is still pending approval.',
    );
    expect(
      mapError(const PostgrestException(message: 'PRICE_MISSING')).message,
      'A reference price is missing for one material. Try again later.',
    );
    expect(
      mapError(const PostgrestException(message: 'PHONE_INVALID')).message,
      'Enter a valid Pakistani mobile number (03XX XXXXXXX).',
    );
    expect(
      mapError(const PostgrestException(message: '23505')).message,
      'That material is already in this pickup.',
    );
  });

  test('unknown errors are not shown raw', () {
    final failure = mapError(const PostgrestException(message: '22000'));
    expect(failure.code, '22000');
    expect(failure.message, 'Something went wrong.');
  });
}
