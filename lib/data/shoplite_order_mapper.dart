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

  /// users/{uid}/orders/{orderId} document-ийг Parcel болгоно.
  /// Ачааны талбарууд захиалгын `cargo` map дотор байна.
  Parcel fromOrderDocument({
    required String path,
    required String orderId,
    required String ownerUid,
    required Map<String, dynamic> order,
    required Map<String, dynamic> profile,
  }) {
    final cargo = order['cargo'] is Map
        ? Map<String, dynamic>.from(order['cargo'] as Map)
        : <String, dynamic>{};
    final items = order['items'] is List ? order['items'] as List : const [];
    final titles = [
      for (final item in items)
        if (item is Map && item['title'] is String) item['title'] as String,
    ].join(', ');
    final history = <Object?>[
      if (cargo['history'] is List) ...cargo['history'] as List,
    ];
    final hasFirstEntry = history.any(
      (entry) =>
          entry is Map && entry['status'] == ParcelStatus.registered.name,
    );
    if (!hasFirstEntry && order['createdAt'] != null) {
      history.insert(0, {
        'title': 'Захиалга бүртгэгдлээ',
        'time': order['createdAt'],
        'status': ParcelStatus.registered.name,
      });
    }

    return fromCargoDocument(orderId, {
      ...cargo,
      'history': history,
      'orderId': path,
      'trackingCode':
          _optionalString(order['trackingCode']) ?? trackingCodeFor(orderId),
      'title': titles.isNotEmpty ? titles : order['title'],
      'store': order['delivery'],
      'items': items,
      'createdAt': order['createdAt'],
      'updatedAt': cargo['updatedAt'] ?? order['updatedAt'],
      'customerName': order['customerName'],
      'phone': order['phone'],
      'address': order['address'],
      'ownerUid': ownerUid,
      'ownerName': profile['name'],
      'ownerPhone': profile['phone'],
      'ownerStudentId': profile['studentId'],
    });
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
    final shippingFeeMnt = _optionalInt(
      data['shippingFeeMnt'],
      'shippingFeeMnt',
    );
    final totalPriceMnt =
        _optionalInt(data['totalPriceMnt'], 'totalPriceMnt') ??
        _optionalInt(data['priceMnt'], 'priceMnt');
    final basePriceMnt =
        _optionalInt(data['basePriceMnt'], 'basePriceMnt') ?? 0;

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
      basePriceMnt: basePriceMnt,
      shippingFeeMnt: shippingFeeMnt,
      totalPriceMnt: totalPriceMnt,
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
      ownerStudentId: _optionalString(data['ownerStudentId']) ?? '',
    );
  }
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
