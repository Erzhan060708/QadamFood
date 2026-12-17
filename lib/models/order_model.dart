class OrderModel {
  final String id;
  final String bagId;
  final String qrCode;
  final String bookingNumber;
  final String? pickupCode;
  final String status; // 'pending' | 'paid' | 'completed' | 'cancelled'
  final DateTime createdAt;

  // Данные пакета (из JOIN)
  final String bagTitle;
  final String storeName;
  final String pickupTime;
  final double discountedPrice;

  OrderModel({
    required this.id,
    required this.bagId,
    required this.qrCode,
    required this.bookingNumber,
    required this.pickupCode,
    required this.status,
    required this.createdAt,
    required this.bagTitle,
    required this.storeName,
    required this.pickupTime,
    required this.discountedPrice,
  });

  bool get isActive => status == 'pending' || status == 'paid';
  bool get isCompleted => status == 'completed' || status == 'cancelled';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final bag = json['bags'] as Map<String, dynamic>?;
    final store = bag?['stores'] as Map<String, dynamic>?;
    final rawCreatedAt = json['created_at'].toString();
    final parsedCreatedAt = DateTime.parse(rawCreatedAt);
    final createdAt = parsedCreatedAt.isUtc
        ? parsedCreatedAt
        : DateTime.utc(
            parsedCreatedAt.year,
            parsedCreatedAt.month,
            parsedCreatedAt.day,
            parsedCreatedAt.hour,
            parsedCreatedAt.minute,
            parsedCreatedAt.second,
            parsedCreatedAt.millisecond,
            parsedCreatedAt.microsecond,
          );

    return OrderModel(
      id: json['id'].toString(),
      bagId: (json['bag_id'] ?? '').toString(),
      qrCode: json['qr_code'] ?? '',
      bookingNumber: json['booking_number'] ?? 'QF-${json['id']}',
      pickupCode: json['pickup_code']?.toString(),
      status: json['status'] ?? 'pending',
      createdAt: createdAt,
      bagTitle: bag?['title'] ?? 'Surprise Bag',
      storeName: store?['name'] ?? 'Store',
      pickupTime:
          bag != null ? '${bag['pickup_start']} - ${bag['pickup_end']}' : '',
      discountedPrice: (bag?['discounted_price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
