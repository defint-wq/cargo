import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/parcel.dart';

part 'parcel_provider/parcel_load_state.dart';

int _compareParcelsOldestFirst(Parcel first, Parcel second) {
  final byCreatedAt = first.createdAt.compareTo(second.createdAt);
  if (byCreatedAt != 0) return byCreatedAt;
  final byTrackingId = first.trackingId.compareTo(second.trackingId);
  if (byTrackingId != 0) return byTrackingId;
  return first.orderId?.compareTo(second.orderId ?? '') ?? 0;
}

class ParcelProvider extends ChangeNotifier {
  ParcelProvider(this._repository);

  final ParcelRepository _repository;
  StreamSubscription<List<Parcel>>? _parcelSubscription;
  StreamSubscription<void>? _shopLiteSubscription;
  String? _activeAccountKey;
  int _listenerGeneration = 0;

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
    String ownerStudentId = '',
    bool isAdmin = false,
  }) async {
    _state = ParcelLoadState.loading;
    _error = null;
    notifyListeners();

    try {
      if (isAdmin) {
        // Импорт амжилтгүй болсон ч бүртгэлтэй ачааг харуулна.
        try {
          await _repository.importAllShopLiteOrders();
        } on FirebaseException catch (error) {
          debugPrint('[admin import] алдаа: ${error.code} ${error.message}');
        }
      } else {
        await _repository.importShopLiteOrders(
          userId: userId,
          ownerName: ownerName,
          ownerPhone: ownerPhone,
          ownerStudentId: ownerStudentId,
        );
      }
      final loaded = await _repository.getParcels(
        userId: userId,
        isAdmin: isAdmin,
      );
      final sorted = [...loaded]..sort(_compareParcelsOldestFirst);
      _parcels = List.unmodifiable(sorted);
      _state = ParcelLoadState.data;
      startListening(
        userId: userId,
        ownerName: ownerName,
        ownerPhone: ownerPhone,
        ownerStudentId: ownerStudentId,
        isAdmin: isAdmin,
      );
    } catch (error) {
      if (error is FirebaseException && error.code == 'unknown') {
        _parcels = const [];
        _error = null;
        _state = ParcelLoadState.data;
        startListening(
          userId: userId,
          ownerName: ownerName,
          ownerPhone: ownerPhone,
          ownerStudentId: ownerStudentId,
          isAdmin: isAdmin,
        );
      } else {
        _error = _friendlyStreamError(error);
        _state = ParcelLoadState.error;
      }
    }

    notifyListeners();
  }

  void startListening({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
    bool isAdmin = false,
  }) {
    final accountKey = '$userId:$isAdmin';
    if (accountKey == _activeAccountKey) return;

    stopListening();
    _activeAccountKey = accountKey;
    final generation = ++_listenerGeneration;

    if (_repository is ParcelStreamRepository) {
      final streamRepository = _repository as ParcelStreamRepository;
      _parcelSubscription = streamRepository
          .watchParcels(userId: userId, isAdmin: isAdmin)
          .listen(
            (parcels) {
              if (generation != _listenerGeneration) return;
              final sorted = [...parcels]..sort(_compareParcelsOldestFirst);
              _parcels = List.unmodifiable(sorted);
              _state = ParcelLoadState.data;
              _error = null;
              notifyListeners();
            },
            onError: (Object error) {
              if (generation != _listenerGeneration) return;
              debugPrint('[cargos] listener алдаа: $error');
              _error = _friendlyStreamError(error);
              _state = ParcelLoadState.error;
              // Алдаа гарсан listener-ийг дараа нь дахин эхлүүлэх боломжтой.
              _activeAccountKey = null;
              notifyListeners();
            },
          );

      if (isAdmin) {
        _shopLiteSubscription = streamRepository.watchAllShopLiteOrders().listen(
          (_) {},
          onError: (Object error) {
            debugPrint('[admin import] listener алдаа: $error');
          },
        );
      } else {
        _shopLiteSubscription = streamRepository
            .watchShopLiteOrders(
              userId: userId,
              ownerName: ownerName,
              ownerPhone: ownerPhone,
              ownerStudentId: ownerStudentId,
            )
            .listen(
              (_) {},
              onError: (Object error) {
                if (generation != _listenerGeneration) return;
                debugPrint('[import] listener алдаа: $error');
                if (error is FirebaseException &&
                    error.code == 'permission-denied') {
                  _error = null;
                } else if (error is FirebaseException &&
                    error.code == 'unknown') {
                  _error = null;
                }
                notifyListeners();
              },
            );
      }
    }
  }

  void stopListening() {
    ++_listenerGeneration;
    _parcelSubscription?.cancel();
    _shopLiteSubscription?.cancel();
    _parcelSubscription = null;
    _shopLiteSubscription = null;
    _activeAccountKey = null;
  }

  Future<void> addParcel(Parcel parcel, {bool isAdmin = false}) async {
    await _repository.addParcel(parcel: parcel);
    await loadParcels(
      userId: parcel.userId,
      ownerName: parcel.ownerName,
      ownerPhone: parcel.ownerPhone,
      ownerStudentId: parcel.ownerStudentId,
      isAdmin: isAdmin,
    );
  }

  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  }) {
    return _repository.saveCargoPricing(
      documentId: documentId,
      weightKg: weightKg,
      basePriceMnt: basePriceMnt,
    );
  }

  Future<void> advanceCargoStatus({required String documentId}) {
    return _repository.advanceCargoStatus(documentId: documentId);
  }

  Object _friendlyStreamError(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'Ачааны мэдээлэлд хандах эрхгүй байна.';
      }
      if (error.code == 'unavailable') {
        return 'Интернэт холболтоо шалгаад дахин оролдоно уу.';
      }
      if (error.code == 'unknown') {
        return 'Ачааны мэдээлэл шинэчлэгдээгүй байна.';
      }
      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!;
      }
    }
    return error;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
