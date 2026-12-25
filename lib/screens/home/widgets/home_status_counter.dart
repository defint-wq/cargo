import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../models/parcel_status.dart';

class HomeStatusCounter extends StatelessWidget {
  const HomeStatusCounter({
    required this.group,
    required this.count,
    required this.onTap,
    super.key,
  });

  final ParcelStatusGroup group;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (group) {
      ParcelStatusGroup.waiting => (
        Icons.inventory_2_outlined,
        const Color(0xFFD97706),
        const Color(0xFFFFF7ED),
      ),
      ParcelStatusGroup.transit => (
        Icons.local_shipping_outlined,
        const Color(0xFF7C3AED),
        const Color(0xFFF5F3FF),
      ),
      ParcelStatusGroup.arrived => (
        Icons.location_on_outlined,
        const Color(0xFF059669),
        const Color(0xFFECFDF5),
      ),
    };

    return Material(
      color: Colors.white,
      borderRadius: AppRadii.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadii.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                '$count',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700, height: 1),
              ),
              const SizedBox(height: 5),
              Text(
                group.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
