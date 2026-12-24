import 'package:flutter/material.dart';

import 'core/router.dart';
import 'core/theme.dart';

class ClothyCargoApp extends StatelessWidget {
  const ClothyCargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Clothy Cargo',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
