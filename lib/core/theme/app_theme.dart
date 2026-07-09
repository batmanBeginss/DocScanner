import 'package:flutter/material.dart';
import 'app_color_scheme.dart';
import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light, AppColorsExtension.light);
  static ThemeData get dark => _build(Brightness.dark, AppColorsExtension.dark);

  static ThemeData _build(Brightness brightness, AppColorsExtension colors) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        secondary: AppColors.secondary,
        onSecondary: AppColors.white,
        error: AppColors.error,
        onError: AppColors.white,
        surface: colors.surface,
        onSurface: colors.textPrimary,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.title3.copyWith(color: colors.textPrimary),
      ),

      textTheme: TextTheme(
        displayLarge: AppTypography.largeTitle.copyWith(color: colors.textPrimary),
        displayMedium: AppTypography.title1.copyWith(color: colors.textPrimary),
        displaySmall: AppTypography.title2.copyWith(color: colors.textPrimary),
        headlineSmall: AppTypography.title3.copyWith(color: colors.textPrimary),
        titleMedium: AppTypography.headline.copyWith(color: colors.textPrimary),
        bodyLarge: AppTypography.body.copyWith(color: colors.textPrimary),
        bodyMedium: AppTypography.callout.copyWith(color: colors.textPrimary),
        bodySmall: AppTypography.subhead.copyWith(color: colors.textSecondary),
        labelLarge: AppTypography.buttonLarge.copyWith(color: colors.textPrimary),
        labelMedium: AppTypography.buttonMedium.copyWith(color: colors.textPrimary),
        labelSmall: AppTypography.buttonSmall.copyWith(color: colors.textPrimary),
      ),

      dividerTheme: DividerThemeData(color: colors.divider, thickness: 1, space: 1),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
      ),

      splashFactory: InkRipple.splashFactory,
    );
  }
}