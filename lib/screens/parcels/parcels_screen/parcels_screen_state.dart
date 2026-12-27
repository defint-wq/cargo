part of '../parcels_screen.dart';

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
  void didUpdateWidget(covariant ParcelsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.group == oldWidget.group &&
        widget.trackingId == oldWidget.trackingId) {
      return;
    }
    _routeGroup = widget.group;
    _searchController.text = widget.trackingId ?? '';
    _selectedFilter = switch (widget.group) {
      ParcelStatusGroup.waiting => _ParcelFilter.warehouse,
      ParcelStatusGroup.transit => _ParcelFilter.transit,
      _ => _ParcelFilter.all,
    };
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
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Бүх ачаа' : 'Миний ачаанууд'),
        centerTitle: false,
      ),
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
                  return PullToRefresh(
                    child: PullToRefresh.fill(
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Ачааны мэдээлэл ачаалж чадсангүй: ${provider.error}',
                        ),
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
                  return PullToRefresh(
                    child: PullToRefresh.fill(
                      _EmptyParcels(searching: query.isNotEmpty),
                    ),
                  );
                }

                return PullToRefresh(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                            ? (documentId, weightKg, basePriceMnt) => context
                                  .read<ParcelProvider>()
                                  .saveCargoPricing(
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
