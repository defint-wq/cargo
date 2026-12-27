part of '../parcel_detail_sheet.dart';

class _OwnerSection extends StatelessWidget {
  const _OwnerSection({required this.parcel});

  final Parcel parcel;

  @override
  Widget build(BuildContext context) {
    if (!(parcel.ownerName.isNotEmpty || parcel.ownerPhone.isNotEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(
          'Эзэмшигч',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (parcel.ownerName.isNotEmpty) Text('Нэр: ${parcel.ownerName}'),
        if (parcel.ownerPhone.isNotEmpty) Text('Утас: ${parcel.ownerPhone}'),
        if (parcel.ownerStudentId.isNotEmpty)
          Text('Оюутны ID: ${parcel.ownerStudentId}'),
      ],
    );
  }
}
