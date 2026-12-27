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

/// Захиалга, ачааны мэдээлэл бүгд users/{uid}/orders дотор байна.
class FirebaseParcelRepository
    implements ParcelRepository, ParcelStreamRepository {
  FirebaseParcelRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final ShopLiteOrderMapper _mapper = const ShopLiteOrderMapper();

  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      _firestore.collection('users').doc(uid).collection('orders');

  Query<Map<String, dynamic>> _query(String userId, bool isAdmin) =>
      isAdmin ? _firestore.collectionGroup('orders') : _orders(userId);

  Future<List<Parcel>> _toParcels(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final profiles = <String, Map<String, dynamic>>{};
    final parcels = <Parcel>[];
    for (final document in snapshot.docs) {
      // Зөвхөн users/{uid}/orders/{orderId} замтайг авна.
      final user = document.reference.parent.parent;
      if (user == null || user.parent.id != 'users') continue;
      final order = document.data();
      if (_isCanceledOrder(order['status'])) continue;
      try {
        final profile = profiles[user.id] ??=
            (await user.get()).data() ?? <String, dynamic>{};
        parcels.add(
          _mapper.fromOrderDocument(
            path: document.reference.path,
            orderId: document.id,
            ownerUid: user.id,
            order: order,
            profile: profile,
          ),
        );
      } on FormatException catch (error) {
        debugPrint('[orders] ${document.id} формат буруу: ${error.message}');
      }
    }
    parcels.sort(_compareOldestFirst);
    return List<Parcel>.unmodifiable(parcels);
  }

  @override
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  }) => _query(userId, isAdmin).snapshots().asyncMap(_toParcels);

  @override
  Future<List<Parcel>> getParcels({
    required String userId,
    bool isAdmin = false,
  }) async => _toParcels(await _query(userId, isAdmin).get());

  /// [documentId] нь захиалгын бүтэн зам (Parcel.orderId).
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
    final reference = _firestore.doc(documentId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Захиалга олдсонгүй.');
      final cargo = snapshot.data()?['cargo'];
      if (cargo is! Map || cargo['status'] != ParcelStatus.warehouse.name) {
        throw StateError('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ.');
      }
      final user = await transaction.get(reference.parent.parent!);
      final studentId = user.data()?['studentId'];
      if (studentId is! String || studentId.trim().isEmpty) {
        throw StateError('Эзний профайлд оюутны ID алга байна.');
      }
      final shippingFeeMnt = calculateCargoShippingFee(
        weightKg: weightKg,
        studentId: studentId,
      );
      final totalPriceMnt = basePriceMnt + shippingFeeMnt;
      transaction.update(reference, {
        'cargo.weightKg': weightKg,
        'cargo.basePriceMnt': basePriceMnt,
        'cargo.shippingFeeMnt': shippingFeeMnt,
        'cargo.totalPriceMnt': totalPriceMnt,
        'cargo.priceMnt': totalPriceMnt,
        'cargo.updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> advanceCargoStatus({required String documentId}) async {
    final reference = _firestore.doc(documentId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Захиалга олдсонгүй.');
      final raw = snapshot.data()?['cargo'];
      final cargo = raw is Map ? raw : const {};
      final current = ParcelStatus.values.firstWhere(
        (status) => status.name == cargo['status'],
        orElse: () => ParcelStatus.registered,
      );
      if (current == ParcelStatus.delivered) {
        throw StateError('Ачааг аль хэдийн олгосон.');
      }
      final next = ParcelStatus.values[current.step];
      if (next == ParcelStatus.transit) {
        final weight = cargo['weightKg'];
        final total = cargo['totalPriceMnt'];
        if (weight is! num ||
            !isValidCargoWeight(weight.toDouble()) ||
            total is! num ||
            total.toInt() <= 0) {
          throw StateError('Эхлээд жинг оруулна уу');
        }
      }
      transaction.update(reference, {
        'cargo.status': next.name,
        'cargo.updatedAt': FieldValue.serverTimestamp(),
        'cargo.history': FieldValue.arrayUnion([
          {
            'title': '${current.label} -> ${next.label}',
            'time': Timestamp.now(),
            'status': next.name,
          },
        ]),
      });
    });
  }

  /// Хэрэглэгч трак кодоо гараар бүртгэх.
  @override
  Future<void> addParcel({required Parcel parcel}) async {
    if (parcel.trackingId.contains('/')) {
      throw StateError('Трак кодод «/» тэмдэг оруулж болохгүй.');
    }
    final reference = _orders(parcel.userId).doc(parcel.trackingId);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reference);
      if (existing.exists) {
        throw StateError('Энэ трак код бүртгэгдсэн байна.');
      }
      transaction.set(reference, {
        'trackingCode': parcel.trackingId,
        'title': parcel.title,
        'delivery': parcel.store,
        'customerName': parcel.ownerName,
        'phone': parcel.ownerPhone,
        'address': '',
        'items': <Object>[],
        'itemCount': 0,
        'total': 0,
        'status': 'pending',
        'createdAt': Timestamp.fromDate(parcel.createdAt),
        'cargo': {'status': ParcelStatus.registered.name},
      });
    });
  }

  /// Хуучин cargos collection дахь жин, статусыг захиалга руу нэг удаа
  /// шилжүүлнэ (зөвхөн админ). Бүгд шилжсэний дараа устгаж болно.
  @override
  Future<void> migrateLegacyCargos() async {
    final cargos = await _firestore.collection('cargos').get();
    for (final document in cargos.docs) {
      final data = document.data();
      final uid = data['ownerUid'];
      if (data['migrated'] == true || uid is! String || uid.isEmpty) continue;
      final sourceId = data['sourceOrderId'] ?? data['orderId'];
      final reference = _orders(uid)
          .doc(sourceId is String ? sourceId : document.id);
      final cargo = <String, dynamic>{
        for (final key in const [
          'status',
          'weightKg',
          'basePriceMnt',
          'shippingFeeMnt',
          'totalPriceMnt',
          'priceMnt',
          'history',
          'updatedAt',
        ])
          if (data[key] != null) key: data[key],
      };
      try {
        final order = await reference.get();
        if (order.exists) {
          if (order.data()?['cargo'] == null) {
            await reference.update({'cargo': cargo});
          }
        } else if (sourceId == null) {
          // Гараар бүртгэсэн ачаа: захиалгын document шинээр үүсгэнэ.
          await reference.set({
            'trackingCode': data['trackingCode'] ?? document.id,
            'title': data['title'] ?? '',
            'delivery': data['store'] ?? '',
            'customerName': data['ownerName'] ?? '',
            'phone': data['ownerPhone'] ?? '',
            'address': '',
            'items': <Object>[],
            'itemCount': 0,
            'total': 0,
            'status': 'pending',
            'createdAt': data['createdAt'] ?? Timestamp.now(),
            'cargo': cargo,
          });
        }
        await document.reference.update({'migrated': true});
      } on FirebaseException catch (error) {
        debugPrint('[migrate] ${document.id} алдаа: ${error.code}');
      }
    }
  }
}
