import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const obsidian = Color(0xFF0F172A);
  static const cobalt = Color(0xFF2563EB);
  static const emerald = Color(0xFF10B981);
  static const background = Color(0xFFFAFAFA);
  static const border = Color(0xFFE2E8F0);
  static const muted = Color(0xFF64748B);
  static const mutedLight = Color(0xFF94A3B8);
}

abstract final class AppRadii {
  static const card = BorderRadius.all(Radius.circular(16));
  static const heroCard = BorderRadius.all(Radius.circular(24));
  static const bottomSheet = BorderRadius.vertical(top: Radius.circular(32));
  static const pill = BorderRadius.all(Radius.circular(999));
}

abstract final class AppTextStyles {
  static final tabularFigures = GoogleFonts.inter(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

abstract final class AppTheme {
  static final lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.cobalt,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.cobalt,
          secondary: AppColors.emerald,
          surface: AppColors.background,
          onSurface: AppColors.obsidian,
          outline: AppColors.border,
        ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.obsidian,
      displayColor: AppColors.obsidian,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.obsidian,
      elevation: 0,
    ),
    dividerColor: AppColors.border,
  );
}
