import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/parcel.dart';

enum ParcelLoadState { initial, loading, data, error }

class ParcelProvider extends ChangeNotifier {
  ParcelProvider(this._repository);

  final ParcelRepository _repository;

  ParcelLoadState _state = ParcelLoadState.initial;
  List<Parcel> _parcels = const [];
  Object? _error;

  ParcelLoadState get state => _state;
  List<Parcel> get parcels => _parcels;
  Object? get error => _error;

  Future<void> loadParcels({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    bool isAdmin = false,
  }) async {
    _state = ParcelLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      if (!isAdmin) {
        await _repository.importShopLiteOrders(
          userId: userId,
          ownerName: ownerName,
          ownerPhone: ownerPhone,
        );
      }
      _parcels = List.unmodifiable(
        await _repository.getParcels(userId: userId, isAdmin: isAdmin),
      );
      _state = ParcelLoadState.data;
    } catch (error) {
      _error = error;
      _state = ParcelLoadState.error;
    }

    notifyListeners();
  }

  Future<void> addParcel(Parcel parcel) async {
    await _repository.addParcel(parcel: parcel);
    await loadParcels(
      userId: parcel.userId,
      ownerName: parcel.ownerName,
      ownerPhone: parcel.ownerPhone,
      isAdmin: true,
    );
  }
}
