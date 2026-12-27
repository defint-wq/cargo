part of '../parcels_screen.dart';

class _ParcelSearchField extends StatelessWidget {
  const _ParcelSearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.muted, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              decoration: const InputDecoration(
                hintText: 'Трак код эсвэл нэрээр хайх',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Хайлт арилгах',
              onPressed: () {
                controller.clear();
                onChanged();
              },
              icon: const Icon(Icons.close_rounded, size: 19),
              color: AppColors.muted,
            ),
        ],
      ),
    );
  }
}
