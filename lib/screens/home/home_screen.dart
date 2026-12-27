import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/parcel_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/parcel_detail_sheet.dart';
import 'widgets/featured_parcel_card.dart';
import 'widgets/home_header.dart';
import 'widgets/home_status_counter.dart';
import 'widgets/recent_parcel_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _trackingController = TextEditingController();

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
    final auth = context.read<AuthProvider?>();
    final path = auth?.isAdmin == true ? '/admin/cargo' : '/cargo';
    context.go(Uri(path: path, queryParameters: query).toString());
  }

  Future<void> _savePricing(
    String documentId,
    double weightKg,
    int basePriceMnt,
  ) {
    return context.read<ParcelProvider>().saveCargoPricing(
      documentId: documentId,
      weightKg: weightKg,
      basePriceMnt: basePriceMnt,
    );
  }

  Future<void> _advanceStatus(String documentId) {
    return context.read<ParcelProvider>().advanceCargoStatus(
      documentId: documentId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelProvider>();
    final isAdmin = context.read<AuthProvider?>()?.isAdmin == true;
    if (provider.state == ParcelLoadState.initial ||
        provider.state == ParcelLoadState.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.cobalt)),
      );
    }
    if (provider.state == ParcelLoadState.error) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Ачааны мэдээлэл ачаалж чадсангүй: ${provider.error}'),
          ),
        ),
      );
    }
    final parcels = provider.parcels;
    final recentParcels = [...parcels]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final featuredParcel = recentParcels
        .where((parcel) => parcel.status == ParcelStatus.transit)
        .firstOrNull;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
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
                                    (parcel) => group.includes(parcel.status),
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
                      onTap: () => showParcelDetails(
                        context,
                        featuredParcel,
                        isAdmin: isAdmin,
                        onSavePricing: isAdmin ? _savePricing : null,
                        onAdvanceStatus: isAdmin ? _advanceStatus : null,
                      ),
                    ),
                  ],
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
                          onTap: () => showParcelDetails(
                            context,
                            parcel,
                            isAdmin: isAdmin,
                            onSavePricing: isAdmin ? _savePricing : null,
                            onAdvanceStatus: isAdmin ? _advanceStatus : null,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
