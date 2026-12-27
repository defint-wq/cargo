part of '../recent_parcel_tile.dart';

class EmptyRecentParcels extends StatelessWidget {
  const EmptyRecentParcels({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Одоогоор бүртгэлтэй ачаа алга.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.muted),
      ),
    );
  }
}
