import 'package:flutter/material.dart';

enum ParcelStatus {
  registered(1, 'Бүртгэгдсэн', Color(0xFF2563EB), Color(0xFFEFF6FF)),
  warehouse(2, 'Агуулахад ирсэн', Color(0xFFD97706), Color(0xFFFFF7ED)),
  transit(3, 'Тээвэрлэж байна', Color(0xFF7C3AED), Color(0xFFF5F3FF)),
  arrived(4, 'Улаанбаатарт ирсэн', Color(0xFF059669), Color(0xFFECFDF5)),
  delivered(5, 'Хүргэгдсэн', Color(0xFF475569), Color(0xFFF1F5F9));

  const ParcelStatus(
    this.step,
    this.label,
    this.badgeColor,
    this.badgeBackground,
  );

  final int step;
  final String label;
  final Color badgeColor;
  final Color badgeBackground;
}

enum ParcelStatusGroup {
  waiting('Хүлээгдэж буй', [ParcelStatus.registered, ParcelStatus.warehouse]),
  transit('Замд', [ParcelStatus.transit]),
  arrived('Ирсэн', [ParcelStatus.arrived, ParcelStatus.delivered]);

  const ParcelStatusGroup(this.label, this.statuses);

  final String label;
  final List<ParcelStatus> statuses;

  bool includes(ParcelStatus status) => statuses.contains(status);
}
