import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/fake_parcel_repository.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../widgets/parcel_detail_sheet.dart';
import 'widgets/featured_parcel_card.dart';
import 'widgets/home_header.dart';
import 'widgets/home_quick_actions.dart';
import 'widgets/home_status_counter.dart';
import 'widgets/recent_parcel_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _trackingController = TextEditingController();
  late final Future<List<Parcel>> _parcels =
      FakeParcelRepository.shared.getParcels(
    userId: FakeParcelRepository.demoUserId,
  );

  @override
  void dispose() {
    _trackingController.dispose();
    super.dispose();
  }

  void _openParcels({ParcelStatusGroup? group, String? trackingId}) {
    final query = <String, String>{
      if (group != null) 'group': group.name,
      if (trackingId != null && trackingId.isNotEmpty) 'tracking': trackingId,
    };
    context.go(Uri(path: '/parcels', queryParameters: query).toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<Parcel>>(
          future: _parcels,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Ачааны мэдээлэл ачаалж чадсангүй: ${snapshot.error}',
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.cobalt),
              );
            }

            final parcels = snapshot.data!;
            final recentParcels = [...parcels]
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
            final featuredParcel = recentParcels
                .where((parcel) => parcel.status == ParcelStatus.transit)
                .firstOrNull;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
                  sliver: SliverList.list(
                    children: [
                      HomeHeader(onNotificationTap: () {}),
                      const SizedBox(height: 24),
                      const HomeSectionHeading(
                        title: 'Ачаагаа хянах',
                        subtitle: 'Трак кодоо оруулаад хүргэлтээ шалгаарай',
                      ),
                      const SizedBox(height: 14),
                      HomeTrackingSearch(
                        controller: _trackingController,
                        onSearch: () => _openParcels(
                          trackingId: _trackingController.text.trim(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          for (final group in ParcelStatusGroup.values)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: group == ParcelStatusGroup.arrived
                                      ? 0
                                      : 10,
                                ),
                                child: HomeStatusCounter(
                                  group: group,
                                  count: parcels
                                      .where(
                                        (parcel) =>
                                            group.includes(parcel.status),
                                      )
                                      .length,
                                  onTap: () => _openParcels(group: group),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (featuredParcel != null) ...[
                        const SizedBox(height: 26),
                        const HomeSectionHeading(
                          title: 'Онцлох ачаа',
                          trailing: 'Шинэчлэгдсэн',
                        ),
                        const SizedBox(height: 12),
                        FeaturedParcelCard(
                          parcel: featuredParcel,
                          onTap: () =>
                              showParcelDetails(context, featuredParcel),
                        ),
                      ],
                      const SizedBox(height: 26),
                      const HomeSectionHeading(title: 'Түргэн үйлдэл'),
                      const SizedBox(height: 14),
                      HomeQuickActions(
                        onAdd: () => context.go('/add'),
                        onAll: () => _openParcels(),
                        onTransit: () =>
                            _openParcels(group: ParcelStatusGroup.transit),
                        onArrived: () =>
                            _openParcels(group: ParcelStatusGroup.arrived),
                      ),
                      const SizedBox(height: 26),
                      HomeSectionHeading(
                        title: 'Сүүлийн ачаанууд',
                        trailing: 'Бүгдийг харах',
                        onTrailingTap: () => _openParcels(),
                      ),
                      const SizedBox(height: 12),
                      if (recentParcels.isEmpty)
                        const EmptyRecentParcels()
                      else
                        for (final parcel in recentParcels.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RecentParcelTile(
                              parcel: parcel,
                              onTap: () => showParcelDetails(context, parcel),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
