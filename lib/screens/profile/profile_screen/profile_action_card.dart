part of '../profile_screen.dart';

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: const Text('Өөрийн мэдээлэл засах'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (sheetContext) => _EditProfileSheet(auth: auth),
            ),
          ),
          const Divider(height: 1, indent: 68, endIndent: 14),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Гарах'),
            onTap: auth.signOut,
          ),
        ],
      ),
    );
  }
}
