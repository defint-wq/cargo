import '../models/parcel.dart';

abstract interface class ParcelRepository {
  Future<List<Parcel>> getParcels({
    required String userId,
    bool isAdmin = false,
  });

  Future<void> addParcel({required Parcel parcel});

  Future<void> importShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  });

  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  });

  Future<void> advanceCargoStatus({required String documentId});
}

abstract interface class ParcelStreamRepository {
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  });

  Stream<void> watchShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  });
}
