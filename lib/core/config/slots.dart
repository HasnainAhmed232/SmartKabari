import '../../domain/enums.dart';

export '../../domain/enums.dart' show PickupSlot;

/// The three delivery windows, in picker order.
abstract final class Slots {
  static const all = PickupSlot.values;

  static String labelFor(String wire) =>
      PickupSlot.tryFromWire(wire)?.shortLabel ?? wire;
}
