part of '../profile_screen.dart';

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.role,
    required this.cargoId,
    required this.studentId,
    required this.name,
  });

  final ProfileRole role;
  final String cargoId;
  final String studentId;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.obsidian,
        borderRadius: AppRadii.heroCard,
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 29,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isNotEmpty
                      ? name
                      : role == ProfileRole.admin
                      ? 'Clothy Cargo админ'
                      : 'Clothy Cargo хэрэглэгч',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Оюутны ID',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: Colors.white60),
                ),
                const SizedBox(height: 2),
                Text(
                  studentId.isNotEmpty ? studentId : cargoId,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFFBFDBFE),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: AppRadii.pill,
            ),
            child: Text(
              role == ProfileRole.admin ? 'АДМИН' : 'ХЭРЭГЛЭГЧ',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFFBFDBFE),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
