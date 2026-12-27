import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/cargo_pricing.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'parcel_repository.dart';
import 'shoplite_order_mapper.dart';

int _compareOldestFirst(Parcel first, Parcel second) {
  final byCreatedAt = first.createdAt.compareTo(second.createdAt);
  if (byCreatedAt != 0) return byCreatedAt;
  final byTrackingId = first.trackingId.compareTo(second.trackingId);
  if (byTrackingId != 0) return byTrackingId;
  return first.orderId?.compareTo(second.orderId ?? '') ?? 0;
}

bool _isCanceledOrder(Object? status) {
  if (status is! String) return false;
  final normalized = status
      .trim()
      .toLowerCase()
      .replaceAll('-', '')
      .replaceAll('_', '')
      .replaceAll(' ', '');
  return normalized == 'cancelled' ||
      normalized == 'canceled' ||
      normalized == 'cancel' ||
      normalized == 'rejected' ||
      normalized == 'deleted' ||
      normalized == 'void' ||
      normalized == 'inactive' ||
      normalized == 'cancellation' ||
      normalized == 'cancell' ||
      normalized == 'cancelleed' ||
      normalized == 'цуцлагдсан' ||
      normalized == 'цуцлэгдсэн';
}

class FirebaseParcelRepository
    implements ParcelRepository, ParcelStreamRepository {
  FirebaseParcelRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final ShopLiteOrderMapper _mapper = const ShopLiteOrderMapper();

  CollectionReference<Map<String, dynamic>> get _cargos =>
      _firestore.collection('cargos');

  /// Тарифын эх сурвалж нь users/{uid}.studentId. Үнэ бодогдохоос өмнөх
  /// (эсвэл ID-гүй) ачаанд хуулж хадгална.
  Future<Map<String, dynamic>> _withStudentId(
    QueryDocumentSnapshot<Map<String, dynamic>> cargo,
  ) async {
    final data = cargo.data();
    final current = data['ownerStudentId'];
    final ownerUid = data['ownerUid'];
    final canWeigh =
        data['status'] != ParcelStatus.transit.name &&
        data['status'] != ParcelStatus.arrived.name &&
        data['status'] != ParcelStatus.delivered.name;
    if (!canWeigh && current is String && current.trim().isNotEmpty) {
      return data;
    }
    if (ownerUid is! String || ownerUid.isEmpty) return data;
    try {
      final user = await _firestore.collection('users').doc(ownerUid).get();
      final studentId = user.data()?['studentId'];
      if (studentId is! String || studentId.trim().isEmpty) return data;
      if (current != studentId.trim()) {
        await cargo.reference.update({'ownerStudentId': studentId.trim()});
      }
      return {...data, 'ownerStudentId': studentId.trim()};
    } on FirebaseException {
      return data;
    }
  }

  @override
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  }) {
    final query = isAdmin
        ? _cargos
        : _cargos.where('ownerUid', isEqualTo: userId);
    return query.snapshots().asyncMap((snapshot) async {
      final parcels = <Parcel>[];
      for (final document in snapshot.docs) {
        try {
          final data = isAdmin
              ? await _withStudentId(document)
              : document.data();
          parcels.add(_mapper.fromCargoDocument(document.id, data));
        } on FormatException catch (error) {
          debugPrint('[cargos] ${document.id} формат буруу: ${error.message}');
          continue;
        }
      }
      parcels.sort(_compareOldestFirst);
      return List<Parcel>.unmodifiable(parcels);
    });
  }

  @override
  Stream<void> watchShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('orders')
        .snapshots()
        .asyncMap((_) async {
          await importShopLiteOrders(
            userId: userId,
            ownerName: ownerName,
            ownerPhone: ownerPhone,
            ownerStudentId: ownerStudentId,
          );
        });
  }

  @override
  Future<void> importShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  }) async {
    late final QuerySnapshot<Map<String, dynamic>> orders;
    try {
      orders = await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .get();
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        debugPrint('[import] users/$userId/orders унших эрхгүй: $error');
        return;
      }
      rethrow;
    }
    final activeOrderIds = <String>{};
    for (final order in orders.docs) {
      try {
        final orderData = order.data();
        activeOrderIds.add(order.id);
        if (_isCanceledOrder(orderData['status'])) {
          await _firestore.runTransaction((transaction) async {
            final cargoReference = _cargos.doc(order.id);
            final existing = await transaction.get(cargoReference);
            if (existing.exists) transaction.delete(cargoReference);
          });
          continue;
        }
        final importedAt = DateTime.now();
        final parcel = _mapper.mapOrder(
          orderId: order.id,
          ownerUid: userId,
          ownerName: ownerName,
          ownerPhone: ownerPhone,
          ownerStudentId: ownerStudentId,
          orderData: orderData,
          importedAt: importedAt,
        );
        final cargoReference = _cargos.doc(order.id);
        final cargoDocument = _mapper.toCargoDocument(
          parcel: parcel,
          orderData: orderData,
          importedAt: importedAt,
        );
        await _firestore.runTransaction((transaction) async {
          final existing = await transaction.get(cargoReference);
          if (existing.exists) return;
          transaction.set(cargoReference, cargoDocument);
        });
      } on FormatException catch (error) {
        debugPrint('[import] ${order.id} захиалгын формат буруу: ${error.message}');
        continue;
      } on FirebaseException catch (error) {
        debugPrint('[import] ${order.id} -> cargos алдаа: ${error.code}');
        if (error.code == 'permission-denied') continue;
        rethrow;
      }
    }

    // Offline cache дутуу байж болох тул ачаа устгахгүй.
    if (orders.metadata.isFromCache) return;

    final importedCargos = await _cargos
        .where('ownerUid', isEqualTo: userId)
        .get();
    for (final cargo in importedCargos.docs) {
      final data = cargo.data();
      final sourceOrderId = data['sourceOrderId'] is String
          ? data['sourceOrderId'] as String
          : data['orderId'] is String
          ? data['orderId'] as String
          : null;
      if (_isCanceledOrder(data['orderStatus']) ||
          _isCanceledOrder(data['status'])) {
        await _firestore.runTransaction((transaction) async {
          transaction.delete(cargo.reference);
        });
        continue;
      }
      if (sourceOrderId == null || activeOrderIds.contains(sourceOrderId)) {
        continue;
      }
      await _firestore.runTransaction((transaction) async {
        transaction.delete(cargo.reference);
      });
    }
  }

  @override
  Stream<void> watchAllShopLiteOrders() {
    return _firestore
        .collectionGroup('orders')
        .snapshots()
        .asyncMap(_importOrdersAsAdmin);
  }

  @override
  Future<void> importAllShopLiteOrders() async {
    await _importOrdersAsAdmin(
      await _firestore.collectionGroup('orders').get(),
    );
  }

  Future<void> _importOrdersAsAdmin(
    QuerySnapshot<Map<String, dynamic>> orders,
  ) async {
    final existingCargos = await _cargos.get();
    final cargoIds = {for (final cargo in existingCargos.docs) cargo.id};
    final profiles = <String, Map<String, dynamic>>{};

    for (final order in orders.docs) {
      // Зөвхөн users/{uid}/orders/{orderId} замтайг авна.
      final userReference = order.reference.parent.parent;
      if (userReference == null || userReference.parent.id != 'users') continue;
      try {
        final orderData = order.data();
        final cargoReference = _cargos.doc(order.id);
        if (_isCanceledOrder(orderData['status'])) {
          if (cargoIds.contains(order.id)) await cargoReference.delete();
          continue;
        }
        if (cargoIds.contains(order.id)) continue;

        final uid = userReference.id;
        final profile = profiles[uid] ??=
            (await userReference.get()).data() ?? <String, dynamic>{};
        String read(String key) {
          final value = profile[key];
          return value is String ? value.trim() : '';
        }

        final importedAt = DateTime.now();
        final parcel = _mapper.mapOrder(
          orderId: order.id,
          ownerUid: uid,
          ownerName: read('name'),
          ownerPhone: read('phone'),
          ownerStudentId: read('studentId'),
          orderData: orderData,
          importedAt: importedAt,
        );
        final cargoDocument = _mapper.toCargoDocument(
          parcel: parcel,
          orderData: orderData,
          importedAt: importedAt,
        );
        await _firestore.runTransaction((transaction) async {
          final existing = await transaction.get(cargoReference);
          if (existing.exists) return;
          transaction.set(cargoReference, cargoDocument);
        });
      } on FormatException catch (error) {
        debugPrint('[admin import] ${order.id} формат буруу: ${error.message}');
      } on FirebaseException catch (error) {
        debugPrint('[admin import] ${order.id} алдаа: ${error.code}');
      }
    }
  }

  @override
  Future<List<Parcel>> getParcels({
    required String userId,
    bool isAdmin = false,
  }) async {
    final snapshot = isAdmin
        ? await _cargos.get()
        : await _cargos.where('ownerUid', isEqualTo: userId).get();
    final parcels = <Parcel>[
      for (final document in snapshot.docs)
        _mapper.fromCargoDocument(
          document.id,
          isAdmin ? await _withStudentId(document) : document.data(),
        ),
    ]..sort(_compareOldestFirst);
    return List.unmodifiable(parcels);
  }

  @override
  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  }) async {
    if (!isValidCargoWeight(weightKg)) {
      throw StateError('Жин 0-ээс их, 1000 кг хүртэл байна.');
    }
    if (basePriceMnt < 0) {
      throw StateError('Үндсэн үнэ буруу байна.');
    }
    final reference = _cargos.doc(documentId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Ачаа олдсонгүй.');
      if (snapshot.data()?['status'] != ParcelStatus.warehouse.name) {
        throw StateError('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ.');
      }
      final ownerUid = snapshot.data()?['ownerUid'];
      var storedId = snapshot.data()?['ownerStudentId'];
      if (ownerUid is String && ownerUid.isNotEmpty) {
        final user = await transaction.get(
          _firestore.collection('users').doc(ownerUid),
        );
        storedId = user.data()?['studentId'] ?? storedId;
      }
      if (storedId is! String || storedId.trim().isEmpty) {
        throw StateError('Эзний профайлд оюутны ID алга байна.');
      }
      final shippingFeeMnt = calculateCargoShippingFee(
        weightKg: weightKg,
        studentId: storedId,
      );
      final totalPriceMnt = basePriceMnt + shippingFeeMnt;
      transaction.update(reference, {
        'weightKg': weightKg,
        'ownerStudentId': storedId.trim(),
        'basePriceMnt': basePriceMnt,
        'shippingFeeMnt': shippingFeeMnt,
        'totalPriceMnt': totalPriceMnt,
        'priceMnt': totalPriceMnt,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> advanceCargoStatus({required String documentId}) async {
    final reference = _cargos.doc(documentId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Ачаа олдсонгүй.');
      final data = snapshot.data();
      final statusName = data?['status'];
      final current = ParcelStatus.values.firstWhere(
        (status) => status.name == statusName,
        orElse: () => ParcelStatus.registered,
      );
      if (current == ParcelStatus.delivered) {
        throw StateError('Ачааг аль хэдийн олгосон.');
      }
      final next = ParcelStatus.values[current.step];
      if (next == ParcelStatus.transit) {
        final weight = data?['weightKg'];
        final total = data?['totalPriceMnt'] ?? data?['priceMnt'];
        if (weight is! num ||
            !isValidCargoWeight(weight.toDouble()) ||
            total is! num ||
            total.toInt() <= 0) {
          throw StateError('Эхлээд жинг оруулна уу');
        }
      }
      transaction.update(reference, {
        'status': next.name,
        'updatedAt': FieldValue.serverTimestamp(),
        'history': FieldValue.arrayUnion([
          {
            'title': '${current.label} -> ${next.label}',
            'time': Timestamp.now(),
            'status': next.name,
            'previousStatus': current.name,
            'newStatus': next.name,
            'previousStatusLabel': current.label,
            'newStatusLabel': next.label,
          },
        ]),
        'statusHistory': FieldValue.arrayUnion([
          {
            'previousStatus': current.name,
            'newStatus': next.name,
            'previousStatusLabel': current.label,
            'newStatusLabel': next.label,
            'changedAt': Timestamp.now(),
          },
        ]),
      });
    });
  }

  @override
  Future<void> addParcel({required Parcel parcel}) async {
    final documentId = parcel.orderId ?? parcel.trackingId;
    final reference = _cargos.doc(documentId);
    const duplicate = 'Энэ трак код бүртгэгдсэн байна.';
    try {
      final sameCode = await _cargos
          .where('trackingCode', isEqualTo: parcel.trackingId)
          .limit(1)
          .get();
      if (sameCode.docs.isNotEmpty) throw StateError(duplicate);
    } on FirebaseException catch (error) {
      // Бусдын ачааг унших эрхгүй бол доорх document ID шалгалт үлдэнэ.
      if (error.code != 'permission-denied') rethrow;
    }
    try {
      // Rules: байхгүй document-ийг уншиж болно, бусдынхыг болохгүй.
      await reference.get();
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') throw StateError(duplicate);
      rethrow;
    }
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reference);
      if (existing.exists) {
        throw StateError(duplicate);
      }

      transaction.set(reference, {
        'ownerUid': parcel.userId,
        'ownerName': parcel.ownerName,
        'ownerPhone': parcel.ownerPhone,
        'ownerStudentId': parcel.ownerStudentId,
        if (parcel.orderId != null) 'sourceOrderId': parcel.orderId,
        if (parcel.orderId != null) 'orderId': parcel.orderId,
        'trackingCode': parcel.trackingId,
        'title': parcel.title,
        'store': parcel.store,
        'orderCustomerName': parcel.orderCustomerName,
        'orderPhone': parcel.orderPhone,
        'orderAddress': parcel.orderAddress,
        'itemCount': parcel.items.fold(
          0,
          (total, item) => total + item.quantity,
        ),
        'items': [
          for (final item in parcel.items)
            {
              'productId': item.productId,
              'title': item.title,
              'price': item.price,
              'quantity': item.quantity,
            },
        ],
        'status': parcel.status.name,
        'createdAt': Timestamp.fromDate(parcel.createdAt),
        'updatedAt': Timestamp.fromDate(parcel.updatedAt),
        'history': [
          for (final entry in parcel.timeline)
            {
              'title': entry.title,
              'time': Timestamp.fromDate(entry.time),
              'status': entry.status?.name,
            },
        ],
      });
    });
  }
}
