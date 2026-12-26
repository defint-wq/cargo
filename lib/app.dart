import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/firebase_auth_repository.dart';
import 'data/parcel_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';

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

class _ClothyCargoAppState extends State<ClothyCargoApp> {
  GoRouter? _router;

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(widget.authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ParcelProvider(widget.parcelRepository),
        ),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.read<AuthProvider>();
          _router ??= createAppRouter(auth);
          return MaterialApp.router(
            title: 'Clothy Cargo',
            theme: AppTheme.lightTheme,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
