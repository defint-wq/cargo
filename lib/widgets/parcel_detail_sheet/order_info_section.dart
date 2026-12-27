part of '../parcel_detail_sheet.dart';

class _OrderInfoSection extends StatelessWidget {
  const _OrderInfoSection({required this.parcel});

  final Parcel parcel;

  @override
  Widget build(BuildContext context) {
    if (!(parcel.orderCustomerName.isNotEmpty ||
        parcel.orderPhone.isNotEmpty ||
        parcel.orderAddress.isNotEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(
          'Захиалгын мэдээлэл',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (parcel.orderCustomerName.isNotEmpty)
          Text('Хүлээн авагч: ${parcel.orderCustomerName}'),
        if (parcel.orderPhone.isNotEmpty) Text('Утас: ${parcel.orderPhone}'),
        if (parcel.orderAddress.isNotEmpty)
          Text('Хаяг: ${parcel.orderAddress}'),
        if (parcel.store.isNotEmpty)
          Text('Хүргэлт: ${_deliveryLabel(parcel.store)}'),
      ],
    );
  }
}
