import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/parcel_detail_sheet.dart';
import '../../widgets/pull_to_refresh.dart';

part 'parcels_screen/parcel_filter.dart';
part 'parcels_screen/parcels_screen_state.dart';
part 'parcels_screen/parcel_search_field.dart';
part 'parcels_screen/parcel_list_tile.dart';
part 'parcels_screen/empty_parcels.dart';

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

String _formatDate(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
