import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';

enum ProfileRole { user, admin }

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
    final studentId =
        auth?.account?.studentId ??
        (activeRole == ProfileRole.user ? 'demo-student' : '');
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

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.auth});

  final AuthProvider auth;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.auth.account?.name ?? '');
    _phone = TextEditingController(text: widget.auth.account?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.auth.completeProfile(name: _name.text, phone: _phone.text);
    if (!mounted || widget.auth.error != null) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppRadii.pill,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Өөрийн мэдээлэл',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Нэр'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Нэрээ оруулна уу.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Утас',
                hintText: '8 оронтой, 6-9-өөр эхэлсэн',
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                return RegExp(r'^[6-9][0-9]{7}$').hasMatch(phone)
                    ? null
                    : 'Утас 6-9 цифрээр эхэлсэн 8 оронтой байна.';
              },
            ),
            if (widget.auth.error != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.auth.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.auth.isLoading ? null : _save,
              child: const Text('Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}
