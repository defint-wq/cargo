part of '../featured_parcel_card.dart';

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
