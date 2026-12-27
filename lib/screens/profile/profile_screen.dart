import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';

part 'profile_screen/profile_role.dart';
part 'profile_screen/user_card.dart';
part 'profile_screen/profile_action_card.dart';
part 'profile_screen/edit_profile_sheet.dart';
part 'profile_screen/edit_profile_sheet_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({this.role, super.key});

  final ProfileRole? role;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    final activeRole =
        role ?? (auth?.isAdmin == true ? ProfileRole.admin : ProfileRole.user);
    final cargoId =
        auth?.uid ??
        (activeRole == ProfileRole.user ? 'demo-user' : 'demo-admin');
    final studentId = auth?.account?.studentId ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл')),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _UserCard(
              role: activeRole,
              cargoId: cargoId,
              studentId: studentId,
              name: auth?.account?.name ?? '',
            ),
            if (auth != null) ...[
              const SizedBox(height: 16),
              _ProfileActionCard(auth: auth),
            ],
          ],
        ),
      ),
    );
  }
}
