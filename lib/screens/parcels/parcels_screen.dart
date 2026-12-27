import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/parcel_detail_sheet.dart';

class ParcelsScreen extends StatefulWidget {
  const ParcelsScreen({
    this.group,
    this.trackingId,
    this.isAdmin = false,
    super.key,
  });

  final ParcelStatusGroup? group;
  final String? trackingId;
  final bool isAdmin;

  @override
  State<ParcelsScreen> createState() => _ParcelsScreenState();
}

enum _ParcelFilter {
  all('Бүгд'),
  warehouse('Агуулах'),
  transit('Замд'),
  arrived('Ирсэн'),
  collected('Авсан');

  const _ParcelFilter(this.label);

  final String label;
}

class _ParcelsScreenState extends State<ParcelsScreen> {
  late final TextEditingController _searchController = TextEditingController(
    text: widget.trackingId ?? '',
  );
  late _ParcelFilter _selectedFilter = switch (widget.group) {
    ParcelStatusGroup.waiting => _ParcelFilter.warehouse,
    ParcelStatusGroup.transit => _ParcelFilter.transit,
    _ => _ParcelFilter.all,
  };
  ParcelStatusGroup? _routeGroup;

  @override
  void initState() {
    super.initState();
    _routeGroup = widget.group;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectFilter(_ParcelFilter filter) {
    setState(() {
      _selectedFilter = filter;
      _routeGroup = null;
    });
  }

  bool _matchesFilter(Parcel parcel) {
    if (_routeGroup != null && !_routeGroup!.includes(parcel.status)) {
      return false;
    }

    return switch (_selectedFilter) {
      _ParcelFilter.all => true,
      _ParcelFilter.warehouse =>
        parcel.status == ParcelStatus.registered ||
            parcel.status == ParcelStatus.warehouse,
      _ParcelFilter.transit => parcel.status == ParcelStatus.transit,
      _ParcelFilter.arrived => parcel.status == ParcelStatus.arrived,
      _ParcelFilter.collected => parcel.status == ParcelStatus.delivered,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Миний ачаанууд'), centerTitle: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: _ParcelSearchField(
              controller: _searchController,
              onChanged: () => setState(() {}),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                for (final filter in _ParcelFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter.label),
                      selected: filter == _selectedFilter,
                      onSelected: (_) => _selectFilter(filter),
                      selectedColor: AppColors.cobalt,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: filter == _selectedFilter
                            ? AppColors.cobalt
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: filter == _selectedFilter
                            ? Colors.white
                            : AppColors.obsidian,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Builder(
              builder: (context) {
                final provider = context.watch<ParcelProvider>();
                if (provider.state == ParcelLoadState.initial ||
                    provider.state == ParcelLoadState.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.cobalt),
                  );
                }
                if (provider.state == ParcelLoadState.error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Ачааны мэдээлэл ачаалж чадсангүй: ${provider.error}',
                      ),
                    ),
                  );
                }
                final query = _searchController.text.trim().toLowerCase();
                final parcels = provider.parcels.where((parcel) {
                  if (!_matchesFilter(parcel)) return false;
                  return query.isEmpty ||
                      parcel.trackingId.toLowerCase().contains(query) ||
                      parcel.title.toLowerCase().contains(query);
                }).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

                if (parcels.isEmpty) {
                  return _EmptyParcels(searching: query.isNotEmpty);
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
                  itemCount: parcels.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) => _ParcelListTile(
                    parcel: parcels[index],
                    onTap: () => showParcelDetails(
                      context,
                      parcels[index],
                      isAdmin: widget.isAdmin,
                      onSavePricing: widget.isAdmin
                          ? (documentId, weightKg, basePriceMnt) =>
                                context.read<ParcelProvider>().saveCargoPricing(
                                  documentId: documentId,
                                  weightKg: weightKg,
                                  basePriceMnt: basePriceMnt,
                                )
                          : null,
                      onAdvanceStatus: widget.isAdmin
                          ? (documentId) => context
                                .read<ParcelProvider>()
                                .advanceCargoStatus(documentId: documentId)
                          : null,
                    ),
                    onCopy: () =>
                        _copyTrackingId(context, parcels[index].trackingId),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyTrackingId(BuildContext context, String trackingId) async {
    await Clipboard.setData(ClipboardData(text: trackingId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Трак код хуулагдлаа'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }
}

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

class _ParcelListTile extends StatelessWidget {
  const _ParcelListTile({
    required this.parcel,
    required this.onTap,
    required this.onCopy,
  });

  final Parcel parcel;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: AppRadii.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: AppRadii.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.obsidian,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parcel.items.isEmpty
                          ? parcel.title
                          : parcel.items
                                .map(
                                  (item) => '${item.title} ×${item.quantity}',
                                )
                                .join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (parcel.ownerName.isNotEmpty ||
                        parcel.ownerPhone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${parcel.ownerName} · ${parcel.ownerPhone}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            parcel.trackingId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Трак код хуулах',
                          onPressed: onCopy,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          color: AppColors.muted,
                        ),
                      ],
                    ),
                    Text(
                      'Шинэчлэгдсэн: ${_formatDate(parcel.updatedAt)}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(maxWidth: 105),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: parcel.status.badgeBackground,
                  borderRadius: AppRadii.pill,
                ),
                child: Text(
                  parcel.status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: parcel.status.badgeColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyParcels extends StatelessWidget {
  const _EmptyParcels({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 46,
              color: AppColors.mutedLight,
            ),
            const SizedBox(height: 12),
            Text(
              searching
                  ? 'Таны хайлтад тохирох ачаа олдсонгүй.'
                  : 'Энэ ангилалд ачаа алга.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
