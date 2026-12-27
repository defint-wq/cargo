import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/parcel_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/bottom_nav.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  String? _loadedAccountKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.read<AuthProvider>();
    final account = auth.account;
    if (account == null) {
      _loadedAccountKey = null;
      context.read<ParcelProvider>().stopListening();
      return;
    }
    final accountKey = '${account.uid}:${account.isAdmin}';
    if (accountKey == _loadedAccountKey) return;
    _loadedAccountKey = accountKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ParcelProvider>().loadParcels(
        userId: account.uid,
        ownerName: account.name,
        ownerPhone: account.phone,
        ownerStudentId: account.studentId,
        isAdmin: account.isAdmin,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAdmin;
    final parcels = context.watch<ParcelProvider>().parcels;
    final hasArrivedParcel = parcels.any(
      (parcel) => parcel.status == ParcelStatus.arrived,
    );
    return Scaffold(
      body: widget.navigationShell,
      extendBody: true,
      bottomNavigationBar: BottomNav(
        currentIndex: isAdmin
            ? switch (widget.navigationShell.currentIndex) {
                3 => 2,
                1 => 1,
                _ => 0,
              }
            : widget.navigationShell.currentIndex,
        onTap: (index) {
          if (isAdmin) {
            widget.navigationShell.goBranch(index == 2 ? 3 : index);
          } else {
            widget.navigationShell.goBranch(index);
          }
        },
        isAdmin: isAdmin,
        showArrivalDot: hasArrivedParcel,
      ),
    );
  }
}
