part of '../parcel_detail_sheet.dart';

class _AdminPanel extends StatelessWidget {
  const _AdminPanel({
    required this.parcel,
    required this.weightController,
    required this.onWeightChanged,
    required this.canWeigh,
    required this.basePrice,
    required this.shippingFee,
    required this.totalPrice,
    required this.saving,
    required this.advancing,
    required this.pricingSaved,
    required this.nextStatus,
    required this.error,
    required this.onSave,
    required this.onAdvance,
  });

  final Parcel parcel;
  final TextEditingController weightController;
  final VoidCallback onWeightChanged;
  final bool canWeigh;
  final int basePrice;
  final int shippingFee;
  final int totalPrice;
  final bool saving;
  final bool advancing;
  final bool pricingSaved;
  final ParcelStatus? nextStatus;
  final String? error;
  final VoidCallback onSave;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          if (parcel.status == ParcelStatus.registered)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Жин оруулахын тулд эхлээд «Агуулахад ирсэн» болгоно уу.',
              ),
            ),
          if (canWeigh)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onWeightChanged(),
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
            label: '1 кг-ийн тариф',
            value:
                '${_formatPrice(cargoPricePerKgFor(parcel.ownerStudentId))} ₮',
          ),
          _AdminPriceRow(
            label: 'Үндсэн үнэ',
            value: '${_formatPrice(basePrice)} ₮',
          ),
          _AdminPriceRow(
            label: 'Тээврийн үнэ',
            value: '${_formatPrice(shippingFee)} ₮',
          ),
          _AdminPriceRow(
            label: 'Нийт үнэ',
            value: '${_formatPrice(totalPrice)} ₮',
            emphasized: true,
          ),
          const SizedBox(height: 12),
          if (canWeigh)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: saving ? null : onSave,
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Үнийн мэдээлэл хадгалах'),
              ),
            ),
          if (nextStatus != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: advancing
                    ? null
                    : (nextStatus == ParcelStatus.transit && !pricingSaved)
                    ? null
                    : onAdvance,
                child: advancing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Дараагийн статус: ${nextStatus!.label}'),
              ),
            ),
            if (nextStatus == ParcelStatus.transit && !pricingSaved)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Эхлээд жинг оруулна уу',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.red),
                ),
              ),
          ],
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}
