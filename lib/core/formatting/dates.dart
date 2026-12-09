import 'package:intl/intl.dart';

import '../config/slots.dart';

abstract final class Dates {
  static String formatDate(DateTime date) => DateFormat('d MMM y').format(date);

  /// e.g. `Fri 6 Dec · Morning`.
  static String formatPickup(DateTime date, String slot) =>
      '${DateFormat('EEE d MMM').format(date)} · ${Slots.labelFor(slot)}';
}
