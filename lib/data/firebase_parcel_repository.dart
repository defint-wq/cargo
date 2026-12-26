import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/parcel.dart';
import 'parcel_repository.dart';
import 'shoplite_order_mapper.dart';

class FirebaseParcelRepository implements ParcelRepository {
  FirebaseParcelRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final ShopLiteOrderMapper _mapper = const ShopLiteOrderMapper();

  CollectionReference<Map<String, dynamic>> get _cargos =>
      _firestore.collection('cargos');

  @override
  Future<void> importShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
  }) async {
    late final QuerySnapshot<Map<String, dynamic>> orders;
    try {
      orders = await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .get();
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') return;
      rethrow;
    }
    for (final order in orders.docs) {
      try {
        final importedAt = DateTime.now();
        final parcel = _mapper.mapOrder(
          orderId: order.id,
          ownerUid: userId,
          ownerName: ownerName,
          ownerPhone: ownerPhone,
          orderData: order.data(),
          importedAt: importedAt,
        );
        final cargoReference = _cargos.doc(order.id);
        final cargoDocument = _mapper.toCargoDocument(
          parcel: parcel,
          orderData: order.data(),
          importedAt: importedAt,
        );
        cargoDocument.remove('status');
        cargoDocument.remove('history');
        await cargoReference.set(cargoDocument, SetOptions(merge: true));
      } on FormatException {
        continue;
      } on FirebaseException catch (error) {
        if (error.code == 'permission-denied') continue;
        rethrow;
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
    final parcels = [
      for (final document in snapshot.docs)
        _mapper.fromCargoDocument(document.id, document.data()),
    ]..sort((first, second) => second.updatedAt.compareTo(first.updatedAt));
    return List.unmodifiable(parcels);
  }

  @override
  Future<void> addParcel({required Parcel parcel}) async {
    final documentId = parcel.orderId ?? parcel.trackingId;
    final reference = _cargos.doc(documentId);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reference);
      if (existing.exists) {
        throw StateError('Cargo $documentId already exists');
      }

      transaction.set(reference, {
        'ownerUid': parcel.userId,
        'ownerName': parcel.ownerName,
        'ownerPhone': parcel.ownerPhone,
        'sourceOrderId': documentId,
        'orderId': documentId,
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
