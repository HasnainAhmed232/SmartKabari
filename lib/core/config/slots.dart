/// Display metadata for the three pickup windows. Wire values match Postgres.
class PickupSlot {
  const PickupSlot(this.wire, this.label);

  final String wire;
  final String label;

  static PickupSlot? fromWire(String wire) {
    for (final slot in Slots.all) {
      if (slot.wire == wire) return slot;
    }
    return null;
  }
}

abstract final class Slots {
  static const all = [
    PickupSlot('morning', 'Morning · 9 am – 12 pm'),
    PickupSlot('afternoon', 'Afternoon · 12 pm – 3 pm'),
    PickupSlot('evening', 'Evening · 3 pm – 6 pm'),
  ];

  static String labelFor(String wire) =>
      PickupSlot.fromWire(wire)?.label.split(' · ').first ?? wire;
}
