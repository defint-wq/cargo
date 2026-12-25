import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/fake_parcel_repository.dart';

enum ProfileRole { user, admin }

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({this.role = ProfileRole.user, super.key});

  final ProfileRole role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл')),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 124),
          children: [
            _UserCard(role: role),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Хятад агуулахын хаяг'),
            const SizedBox(height: 12),
            _WarehouseAddressCard(cargoId: _cargoId),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Цэс'),
            const SizedBox(height: 10),
            _MenuCard(items: _menuItems(context)),
          ],
        ),
      ),
    );
  }

  String get _cargoId =>
      role == ProfileRole.user ? FakeParcelRepository.demoUserId : 'demo-admin';

  List<_ProfileMenuItem> _menuItems(BuildContext context) => switch (role) {
    ProfileRole.user => [
      _ProfileMenuItem(
        title: 'Миний ачаанууд',
        subtitle: 'Захиалгынхаа явцыг хянах',
        icon: Icons.inventory_2_outlined,
        onTap: () => context.go('/parcels'),
      ),
      _ProfileMenuItem(
        title: 'Тусламжийн төв',
        subtitle: 'Түгээмэл асуулт, холбоо барих',
        icon: Icons.headset_mic_outlined,
        onTap: () => _showComingSoon(context, 'Тусламжийн төв'),
      ),
      _ProfileMenuItem(
        title: 'Тээвэрлэлтийн журам',
        icon: Icons.description_outlined,
        onTap: () => _showComingSoon(context, 'Тээвэрлэлтийн журам'),
      ),
      _ProfileMenuItem(
        title: 'Аппын тухай',
        subtitle: 'Clothy Cargo · 1.0.0',
        icon: Icons.info_outline_rounded,
        onTap: () => _showComingSoon(context, 'Аппын тухай'),
        showDivider: false,
      ),
    ],
    ProfileRole.admin => [
      _ProfileMenuItem(
        title: 'Ачаа бүртгэх',
        subtitle: 'Шинэ ачааг бүртгэлд нэмэх',
        icon: Icons.add_box_outlined,
        onTap: () => context.go('/add'),
      ),
      _ProfileMenuItem(
        title: 'Бүх ачаанууд',
        subtitle: 'Ачааны бүртгэлийг харах',
        icon: Icons.inventory_2_outlined,
        onTap: () => context.go('/parcels'),
      ),
      _ProfileMenuItem(
        title: 'Жин, төлөв удирдах',
        icon: Icons.tune_rounded,
        onTap: () => _showComingSoon(context, 'Жин, төлөв удирдах'),
      ),
      _ProfileMenuItem(
        title: 'Тусламжийн төв',
        icon: Icons.headset_mic_outlined,
        onTap: () => _showComingSoon(context, 'Тусламжийн төв'),
        showDivider: false,
      ),
    ],
  };

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature удахгүй нээгдэнэ'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.role});

  final ProfileRole role;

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
                  role == ProfileRole.admin
                      ? 'Clothy Cargo админ'
                      : 'Clothy Cargo хэрэглэгч',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cargo ID',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: Colors.white60),
                ),
                const SizedBox(height: 2),
                Text(
                  role == ProfileRole.admin
                      ? 'demo-admin'
                      : FakeParcelRepository.demoUserId,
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

class _WarehouseAddressCard extends StatelessWidget {
  const _WarehouseAddressCard({required this.cargoId});

  final String cargoId;

  @override
  Widget build(BuildContext context) {
    final addressLines = [
      (label: 'Хүлээн авагч', value: cargoId),
      (label: 'Хаяг', value: '内蒙古自治区二连浩特市'),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warehouse_outlined,
                  color: AppColors.cobalt,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  'Эрээн агуулах',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7ED),
                  borderRadius: AppRadii.pill,
                ),
                child: Text(
                  'ЖИШЭЭ',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFD97706),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          for (var index = 0; index < addressLines.length; index++)
            _CopyAddressLine(
              label: addressLines[index].label,
              value: addressLines[index].value,
              showDivider: index < addressLines.length - 1,
            ),
          const SizedBox(height: 9),
          Text(
            'Жишээ байршил. Бодит хүргэлтийн хаягаа тээвэрлэгчээс баталгаажуулна уу.',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _CopyAddressLine extends StatelessWidget {
  const _CopyAddressLine({
    required this.label,
    required this.value,
    required this.showDivider,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '$label хуулах',
                onPressed: () => _copyAddress(context, value),
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: AppColors.cobalt,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }

  Future<void> _copyAddress(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Хаягийн мэдээлэл хуулагдлаа'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _ProfileMenuItem {
  const _ProfileMenuItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool showDivider;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_ProfileMenuItem> items;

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
          for (var index = 0; index < items.length; index++) ...[
            Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: items[index].onTap,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 2,
                ),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    items[index].icon,
                    size: 19,
                    color: AppColors.obsidian,
                  ),
                ),
                title: Text(
                  items[index].title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: items[index].subtitle == null
                    ? null
                    : Text(
                        items[index].subtitle!,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedLight,
                ),
              ),
            ),
            if (items[index].showDivider && index < items.length - 1)
              const Divider(height: 1, indent: 68, endIndent: 14),
          ],
        ],
      ),
    );
  }
}
