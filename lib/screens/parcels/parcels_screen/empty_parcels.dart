part of '../parcels_screen.dart';

class _EmptyParcels extends StatelessWidget {
  const _EmptyParcels({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 46,
              color: AppColors.mutedLight,
            ),
            const SizedBox(height: 12),
            Text(
              searching
                  ? 'Таны хайлтад тохирох ачаа олдсонгүй.'
                  : 'Энэ ангилалд ачаа алга.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
