import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/firebase_auth_repository.dart';
import 'data/parcel_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';

part 'app/clothy_cargo_app_state.dart';

class ClothyCargoApp extends StatefulWidget {
  const ClothyCargoApp({
    required this.authRepository,
    required this.parcelRepository,
    super.key,
  });

  final FirebaseAuthRepository authRepository;
  final ParcelRepository parcelRepository;

  @override
  State<ClothyCargoApp> createState() => _ClothyCargoAppState();
}
