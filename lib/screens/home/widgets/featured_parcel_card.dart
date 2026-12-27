import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../models/parcel.dart';
import 'home_date_format.dart';

part 'featured_parcel_card/progress_steps.dart';
part 'featured_parcel_card/progress_dot.dart';

class FeaturedParcelCard extends StatelessWidget {
  const FeaturedParcelCard({
    required this.parcel,
    required this.onTap,
    super.key,
  });

  final Parcel parcel;
  final VoidCallback onTap;

  static const _steps = ['Бүртгэл', 'Агуулах', 'Замд', 'УБ-д', 'Олгосон'];

  @override
  Widget build(BuildContext context) {
    final activeStep = parcel.status.step;
    return Material(
      color: AppColors.obsidian,
      borderRadius: AppRadii.heroCard,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.heroCard,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    color: Color(0xFF93C5FD),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ЗАМД ЯВАА',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFFBFDBFE),
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    color: Colors.white70,
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                parcel.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                parcel.trackingId,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Colors.white60, letterSpacing: 0.3),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    color: Colors.white60,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Тооцоолсон хүргэлт',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: Colors.white60),
                  ),
                  const Spacer(),
                  Text(
                    parcel.eta == null
                        ? 'Тодорхойгүй'
                        : formatHomeDate(parcel.eta!),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ProgressSteps(activeStep: activeStep, labels: _steps),
            ],
          ),
        ),
      ),
    );
  }
}
