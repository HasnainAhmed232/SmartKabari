enum UserRole {
  customer,
  collector;

  static UserRole fromWire(String value) => switch (value) {
        'customer' => customer,
        'collector' => collector,
        _ => throw FormatException('Unknown user role: $value')
      };
}

enum PickupSlot {
  morning,
  afternoon,
  evening;

  String get wire => switch (this) {
        morning => 'morning',
        afternoon => 'afternoon',
        evening => 'evening',
      };

  String get label => switch (this) {
        morning => 'Morning · 9 am – 12 pm',
        afternoon => 'Afternoon · 12 pm – 3 pm',
        evening => 'Evening · 3 pm – 6 pm',
      };

  /// The short label used in date lines, e.g. `Morning`.
  String get shortLabel => switch (this) {
        morning => 'Morning',
        afternoon => 'Afternoon',
        evening => 'Evening',
      };

  static PickupSlot fromWire(String value) => switch (value) {
        'morning' => morning,
        'afternoon' => afternoon,
        'evening' => evening,
        _ => throw FormatException('Unknown pickup slot: $value')
      };

  static PickupSlot? tryFromWire(String value) {
    for (final slot in values) {
      if (slot.wire == value) return slot;
    }
    return null;
  }
}

enum AccountStatus {
  pending,
  active,
  suspended;

  static AccountStatus fromWire(String value) => switch (value) {
        'pending' => pending,
        'active' => active,
        'suspended' => suspended,
        _ => throw FormatException('Unknown account status: $value')
      };
}

enum BookingStatus {
  requested,
  accepted,
  inProgress,
  weighed,
  completed,
  cancelled;

  String get wire => switch (this) {
        requested => 'requested',
        accepted => 'accepted',
        inProgress => 'in_progress',
        weighed => 'weighed',
        completed => 'completed',
        cancelled => 'cancelled'
      };
  static BookingStatus fromWire(String value) =>
      BookingStatus.values.firstWhere((e) => e.wire == value,
          orElse: () =>
              throw FormatException('Unknown booking status: $value'));
  bool get isTerminal => this == completed || this == cancelled;
  String get label => switch (this) {
        requested => 'Looking for a kabariwala',
        accepted => 'Kabariwala assigned',
        inProgress => 'Trip started',
        weighed => 'Weights recorded',
        completed => 'Completed',
        cancelled => 'Cancelled'
      };
}
