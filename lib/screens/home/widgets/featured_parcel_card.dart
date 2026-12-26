import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../models/parcel.dart';
import 'home_date_format.dart';

class FeaturedParcelCard extends StatelessWidget {
  const FeaturedParcelCard({
    required this.parcel,
    required this.onTap,
    super.key,
  });

  final Parcel parcel;
  final VoidCallback onTap;

  static const _steps = ['Бүртгэл', 'Агуулах', 'Замд', 'УБ-д', 'Хүрсэн'];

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

class _ProgressSteps extends StatelessWidget {
  const _ProgressSteps({required this.activeStep, required this.labels});

  final int activeStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < labels.length; index++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    _ProgressDot(
                      complete: index < activeStep,
                      active: index == activeStep - 1,
                    ),
                    if (index < labels.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < activeStep - 1
                              ? const Color(0xFF60A5FA)
                              : Colors.white24,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: index < activeStep ? Colors.white : Colors.white54,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot({required this.complete, required this.active});

  final bool complete;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 13,
      height: 13,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: complete ? const Color(0xFF60A5FA) : Colors.transparent,
        border: Border.all(
          color: active ? const Color(0xFF93C5FD) : Colors.white38,
          width: active ? 2 : 1.5,
        ),
      ),
      child: complete
          ? const Icon(Icons.check_rounded, size: 9, color: Colors.white)
          : null,
    );
  }
}
