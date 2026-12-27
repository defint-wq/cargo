part of '../featured_parcel_card.dart';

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
