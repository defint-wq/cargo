import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/parcel.dart';
import '../models/parcel_status.dart';

class ShopLiteOrderMapper {
  const ShopLiteOrderMapper();

  static String trackingCodeFor(String orderId) {
    final normalized = orderId.toUpperCase().replaceAll(
      RegExp('[^A-Z0-9]'),
      '',
    );
    if (normalized.length < 8) return normalized.padLeft(8, '0');
    final end = normalized.length > 20 ? 20 : normalized.length;
    return normalized.substring(0, end);
  }

  Parcel mapOrder({
    required String orderId,
    required String ownerUid,
    required String ownerName,
    required String ownerPhone,
    required Map<String, dynamic> orderData,
    required DateTime importedAt,
  }) {
    final createdAt = _readDate(orderData['createdAt'], 'createdAt');
    final rawItems = orderData['items'];
    if (rawItems is! List || rawItems.isEmpty) {
      throw const FormatException(
        'ShopLite order items must be a non-empty list',
      );
    }

    final items = <ParcelItem>[];
    for (final rawItem in rawItems) {
      if (rawItem is! Map) {
        throw const FormatException('ShopLite order item must be a map');
      }
      final item = Map<String, dynamic>.from(rawItem);
      items.add(
        ParcelItem(
          productId: _readInt(item['productId'], 'items.productId'),
          title: _readString(item['title'], 'items.title'),
          price: _readDouble(item['price'], 'items.price'),
          quantity: _readInt(item['quantity'], 'items.quantity'),
        ),
      );
    }

    final orderCustomerName = _readString(
      orderData['customerName'],
      'customerName',
    );
    final orderPhone = _readString(orderData['phone'], 'phone');
    final orderAddress = _readString(orderData['address'], 'address');
    final delivery = _readString(orderData['delivery'], 'delivery');

    return Parcel(
      trackingId: trackingCodeFor(orderId),
      userId: ownerUid,
      orderId: orderId,
      title: items.map((item) => item.title).join(', '),
      store: delivery,
      status: ParcelStatus.registered,
      createdAt: createdAt,
      updatedAt: importedAt,
      timeline: [
        ParcelTimelineEntry(
          title: 'ShopLite захиалгыг ачаанд бүртгэлээ',
          time: importedAt,
          status: ParcelStatus.registered,
        ),
      ],
      items: items,
      orderCustomerName: orderCustomerName,
      orderPhone: orderPhone,
      orderAddress: orderAddress,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
    );
  }

  Map<String, dynamic> toCargoDocument({
    required Parcel parcel,
    required Map<String, dynamic> orderData,
    required DateTime importedAt,
  }) {
    return {
      'ownerUid': parcel.userId,
      'ownerName': parcel.ownerName,
      'ownerPhone': parcel.ownerPhone,
      'sourceOrderId': parcel.orderId,
      'orderId': parcel.orderId,
      'trackingCode': parcel.trackingId,
      'title': parcel.title,
      'store': parcel.store,
      'orderCustomerName': parcel.orderCustomerName,
      'orderPhone': parcel.orderPhone,
      'orderAddress': parcel.orderAddress,
      'orderStatus': orderData['status'],
      'itemCount': orderData['itemCount'],
      'items': [
        for (final rawItem in orderData['items'] as List)
          Map<String, dynamic>.from(rawItem as Map),
      ],
      'status': ParcelStatus.registered.name,
      'createdAt': Timestamp.fromDate(parcel.createdAt),
      'updatedAt': Timestamp.fromDate(importedAt),
      'history': [
        {
          'title': 'ShopLite захиалгыг ачаанд бүртгэлээ',
          'time': Timestamp.fromDate(importedAt),
          'status': ParcelStatus.registered.name,
        },
      ],
    };
  }

  Parcel fromCargoDocument(String documentId, Map<String, dynamic> data) {
    final itemList = data['items'];
    final items = <ParcelItem>[];
    if (itemList is List) {
      for (final rawItem in itemList) {
        if (rawItem is! Map) continue;
        final item = Map<String, dynamic>.from(rawItem);
        items.add(
          ParcelItem(
            productId: _optionalIntValue(item['productId']) ?? 0,
            title: _optionalString(item['title']) ?? '',
            price: _optionalDoubleValue(item['price']) ?? 0,
            quantity: _optionalIntValue(item['quantity']) ?? 1,
          ),
        );
      }
    }

    final history = data['history'];
    final timeline = <ParcelTimelineEntry>[];
    if (history is List) {
      for (final rawEntry in history) {
        if (rawEntry is! Map) continue;
        final entry = Map<String, dynamic>.from(rawEntry);
        final statusName = entry['status'];
        final title = _optionalString(entry['title']) ?? '';
        final time = _optionalDate(entry['time']);
        if (title.isEmpty || time == null) continue;
        timeline.add(
          ParcelTimelineEntry(
            title: title,
            time: time,
            status: statusName is String ? _parcelStatus(statusName) : null,
          ),
        );
      }
    }

    final statusName = data['status'];
    final createdAt = _optionalDate(data['createdAt']) ?? DateTime.now();
    final updatedAt =
        _optionalDate(data['updatedAt']) ??
        _optionalDate(data['importedAt']) ??
        createdAt;

    return Parcel(
      trackingId: _optionalString(data['trackingCode']) ?? documentId,
      userId: _optionalString(data['ownerUid']) ?? '',
      orderId:
          _optionalString(data['sourceOrderId']) ??
          _optionalString(data['orderId']) ??
          documentId,
      title: _optionalString(data['title']) ?? 'ShopLite захиалга',
      store: _optionalString(data['store']) ?? '',
      status: statusName is String
          ? _parcelStatus(statusName)
          : ParcelStatus.registered,
      weightKg: _optionalDouble(data['weightKg'], 'weightKg'),
      priceMnt: _optionalInt(data['priceMnt'], 'priceMnt'),
      eta: _optionalDate(data['eta']),
      createdAt: createdAt,
      updatedAt: updatedAt,
      timeline: timeline,
      items: items,
      orderCustomerName:
          _optionalString(data['orderCustomerName']) ??
          _optionalString(data['customerName']) ??
          '',
      orderPhone:
          _optionalString(data['orderPhone']) ??
          _optionalString(data['phone']) ??
          '',
      orderAddress:
          _optionalString(data['orderAddress']) ??
          _optionalString(data['address']) ??
          '',
      ownerName: _optionalString(data['ownerName']) ?? '',
      ownerPhone: _optionalString(data['ownerPhone']) ?? '',
    );
  }
}

DateTime _readDate(Object? value, String field) => switch (value) {
  Timestamp timestamp => timestamp.toDate(),
  DateTime date => date,
  _ => throw FormatException('$field must be a Firestore timestamp'),
};

String _readString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException('$field must be a string');
}

int _readInt(Object? value, String field) {
  if (value is num) return value.toInt();
  throw FormatException('$field must be a number');
}

double _readDouble(Object? value, String field) {
  if (value is num) return value.toDouble();
  throw FormatException('$field must be a number');
}

double? _optionalDouble(Object? value, String field) =>
    value == null ? null : _readDouble(value, field);

int? _optionalInt(Object? value, String field) =>
    value == null ? null : _readInt(value, field);

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

DateTime? _optionalDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

double? _optionalDoubleValue(Object? value) =>
    value is num ? value.toDouble() : null;

int? _optionalIntValue(Object? value) => value is num ? value.toInt() : null;

ParcelStatus _parcelStatus(String value) {
  for (final status in ParcelStatus.values) {
    if (status.name == value) return status;
  }
  return ParcelStatus.registered;
}
