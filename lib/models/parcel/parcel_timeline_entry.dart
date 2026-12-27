part of '../parcel.dart';

class ParcelTimelineEntry {
  const ParcelTimelineEntry({
    required this.title,
    required this.time,
    this.status,
  });

  final String title;
  final DateTime time;
  final ParcelStatus? status;
}
