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
import '../../widgets/pull_to_refresh.dart';

part 'home_screen/home_screen_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
