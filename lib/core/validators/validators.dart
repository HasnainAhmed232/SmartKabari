abstract final class Validators {
  static final _phone = RegExp(r'^(?:\+92|0)3\d{9}$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool phone(String value) => _phone.hasMatch(value.trim());

  static bool name(String? value) {
    final length = value?.trim().length ?? 0;
    return length >= 2 && length <= 80;
  }

  static bool address(String? value) {
    final length = value?.trim().length ?? 0;
    return length >= 10 && length <= 160;
  }

  static bool notes(String? value) =>
      value == null || value.trim().length <= 300;

  static bool grams(int value) => value >= 100 && value <= 500000;

  static String? requiredText(String? value, {String label = 'This field'}) =>
      value == null || value.trim().isEmpty ? '$label is required.' : null;

  static String? email(String? value) =>
      value == null || !_email.hasMatch(value.trim())
          ? 'Enter a valid email.'
          : null;

  static String? password(String? value) =>
      value == null || value.length < 8 ? 'Use at least 8 characters.' : null;
}
