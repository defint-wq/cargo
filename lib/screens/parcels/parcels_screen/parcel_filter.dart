part of '../parcels_screen.dart';

enum _ParcelFilter {
  all('Бүгд'),
  warehouse('Агуулах'),
  transit('Замд'),
  arrived('Ирсэн'),
  collected('Олгосон');

  const _ParcelFilter(this.label);

  final String label;
}
