part of '../parcel_repository.dart';

abstract interface class ParcelStreamRepository {
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  });
}
