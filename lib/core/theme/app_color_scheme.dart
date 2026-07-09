import 'package:flutter/material.dart';

/// Reactive neutrals for light/dark mode, accessed via `context.colors`.
/// Brand colors (daisyBush, orange, purple, etc.) stay in AppColors as
/// static constants — they don't change between light/dark, only the
/// neutrals (background, surface, text, border) do.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  static const dark = AppColorsExtension(
    background: Color(0xFF0B0B14),
    surface: Color(0xFF17171F),
    surfaceVariant: Color(0xFF1F1F29),
    border: Color(0xFF2C2C36),
    divider: Color(0xFF2C2C36),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9A9AA5),
    textDisabled: Color(0xFF55555E),
  );

  static const light = AppColorsExtension(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F7F9),
    surfaceVariant: Color(0xFFEFEFF3),
    border: Color(0xFFE3E3E8),
    divider: Color(0xFFE3E3E8),
    textPrimary: Color(0xFF15151F),
    textSecondary: Color(0xFF6B6B75),
    textDisabled: Color(0xFFC6C6C8),
  );

  @override
  AppColorsExtension copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
  }) {
    return AppColorsExtension(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
    );
  }
}

/// Usage: `context.colors.background` instead of hardcoded AppColors.black.
extension AppColorsContext on BuildContext {
  AppColorsExtension get colors => Theme.of(this).extension<AppColorsExtension>()!;
}