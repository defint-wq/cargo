import 'parcel_status.dart';

class Parcel {
  Parcel({
    required this.trackingId,
    required this.userId,
    required this.title,
    required this.store,
    required this.status,
    required this.weightKg,
    required this.priceMnt,
    required this.eta,
    required this.createdAt,
    required this.updatedAt,
    required List<ParcelTimelineEntry> timeline,
  }) : timeline = List.unmodifiable(timeline);

  final String trackingId;
  final String userId;
  final String title;
  final String store;
  final ParcelStatus status;
  final double weightKg;
  final int priceMnt;
  final DateTime eta;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ParcelTimelineEntry> timeline;
}

class ParcelTimelineEntry {
  const ParcelTimelineEntry({required this.title, required this.time});

  final String title;
  final DateTime time;
}
