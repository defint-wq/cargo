import '../models/parcel.dart';

part 'parcel_repository/parcel_stream_repository.dart';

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

  /// Админ: бүх хэрэглэгчийн захиалгаас дутуу ачааг үүсгэнэ.
  Future<void> importAllShopLiteOrders();

  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  });

  Future<void> advanceCargoStatus({required String documentId});
}
