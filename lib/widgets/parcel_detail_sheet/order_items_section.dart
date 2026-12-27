part of '../parcel_detail_sheet.dart';

class _OrderItemsSection extends StatelessWidget {
  const _OrderItemsSection({required this.parcel});

  final Parcel parcel;

  @override
  Widget build(BuildContext context) {
    if (!(parcel.items.isNotEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    );
  }
}
