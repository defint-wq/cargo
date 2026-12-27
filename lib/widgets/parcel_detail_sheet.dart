import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/cargo_pricing.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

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

class _ParcelDetailSheetState extends State<_ParcelDetailSheet> {
  late final TextEditingController _weightController;
  double _savedWeight = 0;
  int _savedBasePrice = 0;
  int _savedTotalPrice = 0;
  bool _saving = false;
  bool _advancing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final parcel = widget.parcel;
    _savedWeight = parcel.weightKg ?? 0;
    _savedBasePrice = parcel.basePriceMnt ?? 0;
    _savedTotalPrice = parcel.totalPriceMnt ?? parcel.priceMnt ?? 0;
    _weightController = TextEditingController(
      text: _savedWeight > 0
          ? _savedWeight.toStringAsFixed(
              _savedWeight.truncateToDouble() == _savedWeight ? 0 : 2,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  double get _liveWeight =>
      double.tryParse(_weightController.text.trim().replaceAll(',', '.')) ?? 0;

  int get _liveBasePrice => _savedBasePrice;

  int get _liveShippingFee => calculateCargoShippingFee(weightKg: _liveWeight);

  int get _liveTotalPrice => calculateCargoTotalPrice(
    basePriceMnt: _liveBasePrice,
    weightKg: _liveWeight,
  );

  bool get _pricingSaved =>
      _liveWeight > 0 &&
      _savedWeight == _liveWeight &&
      _savedBasePrice == _liveBasePrice &&
      _savedTotalPrice == _liveTotalPrice;

  ParcelStatus? get _nextStatus {
    final parcel = widget.parcel;
    if (parcel.status == ParcelStatus.delivered) return null;
    return ParcelStatus.values[parcel.status.step];
  }

  Future<void> _savePricing() async {
    if (widget.onSavePricing == null) return;
    final weight = _liveWeight;
    if (weight <= 0) {
      setState(() => _error = 'Эхлээд жинг оруулна уу');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSavePricing!(
        widget.parcel.orderId ?? widget.parcel.trackingId,
        weight,
        _liveBasePrice,
      );
      if (!mounted) return;
      setState(() {
        _savedWeight = weight;
        _savedBasePrice = _liveBasePrice;
        _savedTotalPrice = _liveTotalPrice;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _advanceStatus() async {
    if (widget.onAdvanceStatus == null) return;
    final next = _nextStatus;
    if (next == ParcelStatus.transit && (!_pricingSaved || _liveWeight <= 0)) {
      setState(() => _error = 'Эхлээд жинг оруулна уу');
      return;
    }
    setState(() {
      _advancing = true;
      _error = null;
    });
    try {
      await widget.onAdvanceStatus!(
        widget.parcel.orderId ?? widget.parcel.trackingId,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _advancing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final parcel = widget.parcel;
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
            if (widget.isAdmin && parcel.status != ParcelStatus.delivered) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: AppRadii.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Админы удирдлага',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Жин (кг)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _AdminPriceRow(
                      label: 'Үндсэн үнэ',
                      value: '${_formatPrice(_liveBasePrice)} ₮',
                    ),
                    _AdminPriceRow(
                      label: 'Тээврийн үнэ',
                      value: '${_formatPrice(_liveShippingFee)} ₮',
                    ),
                    _AdminPriceRow(
                      label: 'Нийт үнэ',
                      value: '${_formatPrice(_liveTotalPrice)} ₮',
                      emphasized: true,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _saving ? null : _savePricing,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Үнийн мэдээлэл хадгалах'),
                      ),
                    ),
                    if (_nextStatus != null) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _advancing
                              ? null
                              : (_nextStatus == ParcelStatus.transit &&
                                    !_pricingSaved)
                              ? null
                              : _advanceStatus,
                          child: _advancing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text('Дараагийн статус: ${_nextStatus!.label}'),
                        ),
                      ),
                      if (_nextStatus == ParcelStatus.transit && !_pricingSaved)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Эхлээд жинг оруулна уу',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.red),
                          ),
                        ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
                      Text('Барааны үнэ: ${item.price.toStringAsFixed(2)}'),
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
              if (parcel.ownerStudentId.isNotEmpty)
                Text('Оюутны ID: ${parcel.ownerStudentId}'),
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
            if (parcel.status == ParcelStatus.arrived && !widget.isAdmin) ...[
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

class _AdminPriceRow extends StatelessWidget {
  const _AdminPriceRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: emphasized ? AppColors.cobalt : AppColors.obsidian,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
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
