import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

Future<void> showParcelDetails(BuildContext context, Parcel parcel) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ParcelDetailSheet(parcel: parcel),
  );
}

class _ParcelDetailSheet extends StatelessWidget {
  const _ParcelDetailSheet({required this.parcel});

  final Parcel parcel;

  @override
  Widget build(BuildContext context) {
    final timeline = [...parcel.timeline]
      ..sort((first, second) => first.time.compareTo(second.time));
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadii.pill,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parcel.title,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        parcel.store,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _StatusBadge(status: parcel.status),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: parcel.trackingId,
                    width: MediaQuery.sizeOf(context).width - 96,
                    height: 76,
                    drawText: false,
                    backgroundColor: const Color(0xFFF8FAFC),
                    errorBuilder: (context, error) => SizedBox(
                      height: 76,
                      child: Center(
                        child: Text(
                          'Бар код үүсгэж чадсангүй',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    parcel.trackingId,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _ParcelMetric(
                    label: 'Жин',
                    value: parcel.weightKg == null
                        ? 'Агуулахад бүртгэнэ'
                        : '${_formatWeight(parcel.weightKg!)} кг',
                    icon: Icons.scale_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ParcelMetric(
                    label: 'Тээврийн үнэ',
                    value: parcel.priceMnt == null
                        ? 'Агуулахад бүртгэнэ'
                        : '${_formatPrice(parcel.priceMnt!)} ₮',
                    icon: Icons.payments_outlined,
                  ),
                ),
              ],
            ),
            if (parcel.items.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                'Захиалгын бараа',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final item in parcel.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text('${item.title} × ${item.quantity}')),
                      const SizedBox(width: 12),
                      Text('\$${item.price.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
            ],
            if (parcel.orderCustomerName.isNotEmpty ||
                parcel.orderPhone.isNotEmpty ||
                parcel.orderAddress.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Захиалгын мэдээлэл',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (parcel.orderCustomerName.isNotEmpty)
                Text('Хүлээн авагч: ${parcel.orderCustomerName}'),
              if (parcel.orderPhone.isNotEmpty)
                Text('Утас: ${parcel.orderPhone}'),
              if (parcel.orderAddress.isNotEmpty)
                Text('Хаяг: ${parcel.orderAddress}'),
              if (parcel.store.isNotEmpty)
                Text('Хүргэлт: ${_deliveryLabel(parcel.store)}'),
            ],
            if (parcel.ownerName.isNotEmpty ||
                parcel.ownerPhone.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Эзэмшигч',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (parcel.ownerName.isNotEmpty) Text('Нэр: ${parcel.ownerName}'),
              if (parcel.ownerPhone.isNotEmpty)
                Text('Утас: ${parcel.ownerPhone}'),
            ],
            const SizedBox(height: 24),
            Text(
              'Хүргэлтийн явц',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            if (timeline.isEmpty)
              Text(
                'Одоогоор явцын мэдээлэл алга.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              )
            else
              for (var index = 0; index < timeline.length; index++)
                _TimelineItem(
                  entry: timeline[index],
                  isLast: index == timeline.length - 1,
                ),
            if (parcel.status == ParcelStatus.arrived) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showDeliveryToast(context),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Хүргэлт захиалах'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showDeliveryToast(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Хүргэлт захиалах боломж удахгүй нээгдэнэ'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final ParcelStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: status.badgeBackground,
        borderRadius: AppRadii.pill,
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: status.badgeColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ParcelMetric extends StatelessWidget {
  const _ParcelMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.muted),
          const SizedBox(height: 9),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.entry, required this.isLast});

  final ParcelTimelineEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.cobalt,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(width: 1, height: 38, color: AppColors.border),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDateTime(entry.time),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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
