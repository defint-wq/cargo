import 'package:flutter/material.dart';

import '../../../core/theme.dart';

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    required this.onAdd,
    required this.onAll,
    required this.onTransit,
    required this.onArrived,
    super.key,
  });

  final VoidCallback onAdd;
  final VoidCallback onAll;
  final VoidCallback onTransit;
  final VoidCallback onArrived;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (label: 'Ачаа бүртгэх', icon: Icons.add_box_outlined, onTap: onAdd),
      (label: 'Бүх ачаа', icon: Icons.inventory_2_outlined, onTap: onAll),
      (
        label: 'Замд яваа',
        icon: Icons.local_shipping_outlined,
        onTap: onTransit,
      ),
      (
        label: 'Ирсэн ачаа',
        icon: Icons.where_to_vote_outlined,
        onTap: onArrived,
      ),
    ];

    return Row(
      children: [
        for (var index = 0; index < actions.length; index++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == actions.length - 1 ? 0 : 8,
              ),
              child: Material(
                color: Colors.white,
                borderRadius: AppRadii.card,
                child: InkWell(
                  onTap: actions[index].onTap,
                  borderRadius: AppRadii.card,
                  child: Container(
                    height: 88,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadii.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          actions[index].icon,
                          color: AppColors.cobalt,
                          size: 21,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          actions[index].label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.obsidian,
                                fontWeight: FontWeight.w600,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
