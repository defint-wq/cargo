part of '../parcel.dart';

class ParcelItem {
  const ParcelItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
  });

  final int productId;
  final String title;
  final double price;
  final int quantity;
}
