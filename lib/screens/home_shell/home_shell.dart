import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/fake_parcel_repository.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../widgets/bottom_nav.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final Future<List<Parcel>> _parcels = FakeParcelRepository.shared
      .getParcels(userId: FakeParcelRepository.demoUserId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Parcel>>(
      future: _parcels,
      builder: (context, snapshot) {
        final hasArrivedParcel =
            snapshot.data?.any(
              (parcel) => parcel.status == ParcelStatus.arrived,
            ) ??
            false;
        return Scaffold(
          body: widget.navigationShell,
          extendBody: true,
          bottomNavigationBar: BottomNav(
            currentIndex: widget.navigationShell.currentIndex,
            onTap: widget.navigationShell.goBranch,
            showArrivalDot: hasArrivedParcel,
          ),
        );
      },
    );
  }
}
