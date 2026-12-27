import 'package:flutter/material.dart';

import '../../../core/theme.dart';

part 'home_header/home_section_heading.dart';
part 'home_header/home_tracking_search.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.onNotificationTap, super.key});

  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.cobalt,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.local_shipping_outlined, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CLOTHY CARGO',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Сайн байна уу!',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onNotificationTap,
          icon: const Icon(Icons.notifications_none_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.obsidian,
            fixedSize: const Size(44, 44),
          ),
        ),
      ],
    );
  }
}
