part of '../theme.dart';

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
