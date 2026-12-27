import 'package:flutter/material.dart';

part 'parcel_status/parcel_status_group.dart';

enum ParcelStatus {
  registered(1, 'Бүртгүүлсэн', Color(0xFF2563EB), Color(0xFFEFF6FF)),
  warehouse(2, 'Агуулахад ирсэн', Color(0xFFD97706), Color(0xFFFFF7ED)),
  transit(3, 'Тээвэрлэж байна', Color(0xFF7C3AED), Color(0xFFF5F3FF)),
  arrived(4, 'УБ-д ирсэн', Color(0xFF059669), Color(0xFFECFDF5)),
  delivered(5, 'Олгосон', Color(0xFF475569), Color(0xFFF1F5F9));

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
