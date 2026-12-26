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
  });
}
