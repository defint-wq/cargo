import 'parcel_status.dart';

part 'parcel/parcel_item.dart';
part 'parcel/parcel_timeline_entry.dart';

class Parcel {
  Parcel({
    required this.trackingId,
    required this.userId,
    required this.title,
    required this.store,
    required this.status,
    this.weightKg,
    this.priceMnt,
    this.basePriceMnt,
    this.shippingFeeMnt,
    this.totalPriceMnt,
    this.eta,
    required this.createdAt,
    required this.updatedAt,
    required List<ParcelTimelineEntry> timeline,
    this.items = const [],
    this.orderCustomerName = '',
    this.orderPhone = '',
    this.orderAddress = '',
    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerStudentId = '',
    this.orderId,
  }) : timeline = List.unmodifiable(timeline);

  final String trackingId;
  final String userId;
  final String title;
  final String store;
  final ParcelStatus status;
  final double? weightKg;
  final int? priceMnt;
  final int? basePriceMnt;
  final int? shippingFeeMnt;
  final int? totalPriceMnt;
  final DateTime? eta;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ParcelTimelineEntry> timeline;
  final List<ParcelItem> items;
  final String orderCustomerName;
  final String orderPhone;
  final String orderAddress;
  final String ownerName;
  final String ownerPhone;
  final String ownerStudentId;
  final String? orderId;
}
