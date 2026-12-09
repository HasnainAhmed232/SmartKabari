class Receipt {
  const Receipt(
      {required this.receiptNo,
      required this.bookingId,
      required this.amountPaisa,
      required this.paidAt,
      this.slipNo,
      this.method = 'cash'});
  final String receiptNo, bookingId;
  final String? slipNo;
  final String method;
  final int amountPaisa;
  final DateTime paidAt;
  factory Receipt.fromMap(Map<String, dynamic> m) {
    final booking = m['booking'] as Map<String, dynamic>?;
    return Receipt(
        receiptNo: m['receipt_no'] as String,
        bookingId: m['booking_id'] as String,
        slipNo: (m['slip_no'] ?? booking?['slip_no']) as String?,
        method: (m['method'] ?? 'cash') as String,
        amountPaisa: (m['amount_paisa'] as num).toInt(),
        paidAt: DateTime.parse(m['paid_at'] as String));
  }
}
