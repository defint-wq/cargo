part of '../parcel_detail_sheet.dart';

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

  bool get _canWeigh => widget.parcel.status == ParcelStatus.warehouse;

  int get _liveShippingFee => _canWeigh
      ? calculateCargoShippingFee(
          weightKg: _liveWeight,
          studentId: widget.parcel.ownerStudentId,
        )
      : widget.parcel.shippingFeeMnt ?? 0;

  int get _liveTotalPrice =>
      _canWeigh ? _liveBasePrice + _liveShippingFee : _savedTotalPrice;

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
    if (!isValidCargoWeight(weight)) {
      setState(() => _error = 'Жин 0-ээс их, 1000 кг хүртэл байна.');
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
      setState(() => _error = error is StateError ? error.message : '$error');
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
      setState(() => _error = error is StateError ? error.message : '$error');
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
                    value: (parcel.shippingFeeMnt ?? 0) > 0
                        ? '${_formatPrice(parcel.shippingFeeMnt!)} ₮'
                        : parcel.priceMnt == null
                        ? 'Агуулахад бүртгэнэ'
                        : '${_formatPrice(parcel.priceMnt!)} ₮',
                    icon: Icons.payments_outlined,
                  ),
                ),
              ],
            ),
            if (widget.isAdmin && parcel.status != ParcelStatus.delivered) ...[
              const SizedBox(height: 18),
              _AdminPanel(
                parcel: parcel,
                weightController: _weightController,
                onWeightChanged: () => setState(() {}),
                canWeigh: _canWeigh,
                basePrice: _liveBasePrice,
                shippingFee: _liveShippingFee,
                totalPrice: _liveTotalPrice,
                saving: _saving,
                advancing: _advancing,
                pricingSaved: _pricingSaved,
                nextStatus: _nextStatus,
                error: _error,
                onSave: _savePricing,
                onAdvance: _advanceStatus,
              ),
            ],
            _OrderItemsSection(parcel: parcel),
            _OrderInfoSection(parcel: parcel),
            _OwnerSection(parcel: parcel),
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
