part of '../parcel_repository.dart';

abstract interface class ParcelStreamRepository {
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  });

  Stream<void> watchAllShopLiteOrders();

  Stream<void> watchShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  });
}
