import '../models/parcel.dart';

abstract interface class ParcelRepository {
  Future<List<Parcel>> getParcels({required String userId});
}
