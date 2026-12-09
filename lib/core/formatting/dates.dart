import 'package:intl/intl.dart';

import '../../domain/enums.dart';

abstract final class Dates {
  static String formatDate(DateTime date) => DateFormat('d MMM y').format(date);

  /// e.g. `Fri 6 Dec · Morning`.
  static String formatPickup(DateTime date, PickupSlot slot) =>
      '${DateFormat('EEE d MMM').format(date)} · ${slot.shortLabel}';
}
