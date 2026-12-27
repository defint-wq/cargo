part of '../parcel_detail_sheet.dart';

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
