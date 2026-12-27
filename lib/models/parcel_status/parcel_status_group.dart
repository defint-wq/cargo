part of '../parcel_status.dart';

enum ParcelStatusGroup {
  waiting('Хүлээгдэж буй', [ParcelStatus.registered, ParcelStatus.warehouse]),
  transit('Замд', [ParcelStatus.transit]),
  arrived('Ирсэн', [ParcelStatus.arrived, ParcelStatus.delivered]);

  const ParcelStatusGroup(this.label, this.statuses);

  final String label;
  final List<ParcelStatus> statuses;

  bool includes(ParcelStatus status) => statuses.contains(status);
}
