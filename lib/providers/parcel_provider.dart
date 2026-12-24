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

  Future<void> loadParcels({required String userId}) async {
    _state = ParcelLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      _parcels = List.unmodifiable(
        await _repository.getParcels(userId: userId),
      );
      _state = ParcelLoadState.data;
    } catch (error) {
      _error = error;
      _state = ParcelLoadState.error;
    }

    notifyListeners();
  }
}
