import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/error/app_failure.dart';

AppFailure mapError(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is PostgrestException) {
    final code = error.message.split(RegExp(r'[\s:]')).first;
    return AppFailure(code: code, message: _message(code), isRetryable: false);
  }
  if (error is AuthException) {
    return AppFailure(
        code: 'AUTH',
        message: _message(error.statusCode ?? 'AUTH'),
        isRetryable: false);
  }
  if (error is SocketException || error is TimeoutException) {
    return const AppFailure(
        code: 'NETWORK',
        message: 'Check your connection and try again.',
        isRetryable: true);
  }
  return const AppFailure(
      code: 'UNKNOWN', message: 'Something went wrong.', isRetryable: true);
}

String _message(String code) => switch (code) {
      'BOOKING_ALREADY_TAKEN' =>
        'Another kabariwala accepted this pickup first.',
      'INVALID_STATE' =>
        'This pickup has already moved on. Refresh to see the latest status.',
      'NOT_PARTICIPANT' => "You don't have access to this pickup.",
      'COLLECTOR_NOT_ACTIVE' =>
        'Your collector account is still pending approval.',
      'PRICE_MISSING' =>
        'A reference price is missing for one material. Try again later.',
      'INVALID_QUANTITY' =>
        'Check the weights. Each material needs a valid amount.',
      'INVALID_SLOT' ||
      'INVALID_DATE' =>
        'Choose a pickup date within the next 14 days.',
      'PHONE_INVALID' =>
        'Enter a valid Pakistani mobile number (03XX XXXXXXX).',
      '23505' => 'That material is already in this pickup.',
      'PGRST301' || 'JWT' => 'Your session expired. Please sign in again.',
      '401' || 'AUTH' => 'Email or password is incorrect.',
      'NETWORK' ||
      'TIMEOUT' =>
        "Can't reach SmartKabari. Check your internet and retry.",
      _ => 'Something went wrong.'
    };
