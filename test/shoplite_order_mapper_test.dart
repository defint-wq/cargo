import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cargo/data/shoplite_order_mapper.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = ShopLiteOrderMapper();
  final orderCreatedAt = DateTime(2026, 12, 19, 10, 30);
  final importedAt = DateTime(2026, 12, 25, 12);
  final orderData = <String, dynamic>{
    'localId': 2,
    'createdAt': Timestamp.fromDate(orderCreatedAt),
    'status': 'pending',
    'customerName': 'ShopLite buyer',
    'phone': '99112233',
    'address': 'Ulaanbaatar',
    'delivery': 'standard',
    'itemCount': 3,
    'total': 65000.0,
    'items': [
      {'productId': 7, 'title': 'Winter coat', 'price': 20000.0, 'quantity': 2},
      {'productId': 8, 'title': 'Hat', 'price': 25000.0, 'quantity': 1},
    ],
  };

  test('maps ShopLite order details without cargo weight or freight price', () {
    final parcel = mapper.mapOrder(
      orderId: '1797490859717249-2',
      ownerUid: 'firebase-user-id',
      ownerName: 'Cargo owner',
      ownerPhone: '99112233',
      ownerStudentId: 'B123456',
      orderData: orderData,
      importedAt: importedAt,
    );

    expect(parcel.orderId, '1797490859717249-2');
    expect(parcel.trackingId, '17974908597172492');
    expect(parcel.status, ParcelStatus.registered);
    expect(parcel.weightKg, isNull);
    expect(parcel.priceMnt, isNull);
    expect(parcel.createdAt, orderCreatedAt);
    expect(parcel.updatedAt, orderCreatedAt);
    expect(parcel.ownerName, 'Cargo owner');
    expect(parcel.ownerPhone, '99112233');
    expect(parcel.items, hasLength(2));
    expect(parcel.items.first.title, 'Winter coat');
    expect(parcel.items.first.quantity, 2);
    expect(parcel.items.first.price, 20000.0);
    expect(parcel.timeline.single.time, importedAt);
    expect(parcel.timeline.single.status, ParcelStatus.registered);

    final cargoData = mapper.toCargoDocument(
      parcel: parcel,
      orderData: orderData,
      importedAt: importedAt,
    );
    expect(cargoData['sourceOrderId'], parcel.orderId);
    expect(cargoData['status'], 'registered');
    expect(cargoData['history'], hasLength(1));
    expect(cargoData.containsKey('weightKg'), isFalse);
    expect(cargoData.containsKey('priceMnt'), isFalse);
    expect(cargoData['items'], orderData['items']);
    expect(cargoData['createdAt'], Timestamp.fromDate(orderCreatedAt));
    expect(cargoData['updatedAt'], Timestamp.fromDate(orderCreatedAt));
    expect(cargoData['basePriceMnt'], 0);
    expect(cargoData['totalPriceMnt'], 0);
  });

  test('tracking code is uppercase Latin alphanumeric and 8-20 characters', () {
    expect(ShopLiteOrderMapper.trackingCodeFor('ab-c_123'), '00ABC123');
    expect(ShopLiteOrderMapper.trackingCodeFor('abc-12345-x'), 'ABC12345X');
    expect(
      ShopLiteOrderMapper.trackingCodeFor('abcdefghijklmnopqrstuvwxyz123'),
      'ABCDEFGHIJKLMNOPQRST',
    );
  });

  test('reads legacy cargo documents with optional fields', () {
    final parcel = mapper.fromCargoDocument('legacy-order', {
      'trackingCode': 'LEGACY01',
      'ownerUid': 'firebase-user-id',
      'sourceOrderId': 'legacy-order',
      'title': 'Legacy cargo',
      'store': 'standard',
      'items': [],
      'createdAt': Timestamp.fromDate(orderCreatedAt),
      'updatedAt': Timestamp.fromDate(importedAt),
      'status': 'unknown-status',
    });

    expect(parcel.trackingId, 'LEGACY01');
    expect(parcel.status, ParcelStatus.registered);
    expect(parcel.timeline, isEmpty);
  });
}
