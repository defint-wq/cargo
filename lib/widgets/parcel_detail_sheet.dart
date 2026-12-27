import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/cargo_pricing.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

part 'parcel_detail_sheet/parcel_detail_sheet_state.dart';
part 'parcel_detail_sheet/admin_panel.dart';
part 'parcel_detail_sheet/order_items_section.dart';
part 'parcel_detail_sheet/order_info_section.dart';
part 'parcel_detail_sheet/owner_section.dart';
part 'parcel_detail_sheet/status_badge.dart';
part 'parcel_detail_sheet/admin_price_row.dart';
part 'parcel_detail_sheet/parcel_metric.dart';
part 'parcel_detail_sheet/timeline_item.dart';

Future<void> showParcelDetails(
  BuildContext context,
  Parcel parcel, {
  bool isAdmin = false,
  Future<void> Function(String documentId, double weightKg, int basePriceMnt)?
  onSavePricing,
  Future<void> Function(String documentId)? onAdvanceStatus,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ParcelDetailSheet(
      parcel: parcel,
      isAdmin: isAdmin,
      onSavePricing: onSavePricing,
      onAdvanceStatus: onAdvanceStatus,
    ),
  );
}

class _ParcelDetailSheet extends StatefulWidget {
  const _ParcelDetailSheet({
    required this.parcel,
    required this.isAdmin,
    this.onSavePricing,
    this.onAdvanceStatus,
  });

  final Parcel parcel;
  final bool isAdmin;
  final Future<void> Function(
    String documentId,
    double weightKg,
    int basePriceMnt,
  )?
  onSavePricing;
  final Future<void> Function(String documentId)? onAdvanceStatus;

  @override
  State<_ParcelDetailSheet> createState() => _ParcelDetailSheetState();
}

String _formatWeight(double weight) =>
    weight == weight.roundToDouble() ? weight.toInt().toString() : '$weight';

String _formatPrice(int price) {
  final digits = price.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}

String _formatDateTime(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String _deliveryLabel(String delivery) => switch (delivery) {
  'standard' => 'Энгийн хүргэлт',
  'express' => 'Шуурхай хүргэлт',
  _ => delivery,
};
