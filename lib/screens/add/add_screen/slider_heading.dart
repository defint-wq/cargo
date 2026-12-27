part of '../add_screen.dart';

class _SliderHeading extends StatelessWidget {
  const _SliderHeading({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.cobalt, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
