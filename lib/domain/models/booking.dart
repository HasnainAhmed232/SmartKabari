import '../enums.dart';
import 'booking_item.dart';

class Booking {
  const Booking(
      {required this.id,
      required this.slipNo,
      required this.status,
      required this.addressLine,
      required this.area,
      required this.city,
      required this.pickupDate,
      required this.slot,
      required this.estimatedTotalPaisa,
      required this.items,
      this.customerId,
      this.collectorId,
      this.notes,
      this.finalTotalPaisa,
      this.acceptedAt,
      this.startedAt,
      this.weighedAt,
      this.completedAt,
      this.cancelledAt,
      this.createdAt,
      this.collectorName,
      this.collectorPhone,
      this.customerName,
      this.customerPhone});
  final String id, slipNo, addressLine, area, city;
  final BookingStatus status;
  final PickupSlot slot;
  final DateTime pickupDate;
  final int estimatedTotalPaisa;
  final int? finalTotalPaisa;
  final List<BookingItem> items;
  final String? customerId, collectorId, notes;
  final DateTime? acceptedAt,
      startedAt,
      weighedAt,
      completedAt,
      cancelledAt,
      createdAt;
  final String? collectorName, collectorPhone, customerName, customerPhone;
  bool get isActive => !status.isTerminal;
  bool get isTerminal => status.isTerminal;
  bool get canCancel =>
      status == BookingStatus.requested || status == BookingStatus.accepted;
  bool get canConfirm => status == BookingStatus.weighed;
  String? get firstNameOfCollector =>
      collectorName?.trim().split(RegExp(r'\s+')).first;
  factory Booking.fromMap(Map<String, dynamic> m) {
    final c = m['collector'] as Map<String, dynamic>?;
    final u = m['customer'] as Map<String, dynamic>?;
    DateTime? timestamp(String key) {
      final value = m[key];
      return value == null ? null : DateTime.parse(value as String);
    }

    return Booking(
        id: m['id'] as String,
        slipNo: m['slip_no'] as String,
        status: BookingStatus.fromWire(m['status'] as String),
        addressLine: m['address_line'] as String,
        area: m['area'] as String,
        city: m['city'] as String,
        pickupDate: DateTime.parse(m['pickup_date'] as String),
        slot: PickupSlot.fromWire(m['slot'] as String),
        estimatedTotalPaisa: (m['estimated_total_paisa'] as num).toInt(),
        customerId: m['customer_id'] as String?,
        collectorId: m['collector_id'] as String?,
        notes: m['notes'] as String?,
        finalTotalPaisa: (m['final_total_paisa'] as num?)?.toInt(),
        acceptedAt: timestamp('accepted_at'),
        startedAt: timestamp('started_at'),
        weighedAt: timestamp('weighed_at'),
        completedAt: timestamp('completed_at'),
        cancelledAt: timestamp('cancelled_at'),
        createdAt: timestamp('created_at'),
        items: ((m['booking_items'] as List? ?? const [])
                .cast<Map<String, dynamic>>())
            .map(BookingItem.fromMap)
            .toList(),
        collectorName: c?['full_name'] as String?,
        collectorPhone: c?['phone'] as String?,
        customerName: u?['full_name'] as String?,
        customerPhone: u?['phone'] as String?);
  }
}
