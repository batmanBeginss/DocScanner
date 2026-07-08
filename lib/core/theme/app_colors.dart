import 'package:flutter/material.dart';

/// Single, fixed color palette for the app.
///
/// This app ships ONE theme only (no light/dark mode), so these are used
/// directly as constants rather than resolved through a ThemeExtension pair.
///
/// NOTE: A couple of hex values in the source design file (Colors.png) look
/// like copy/paste placeholders rather than real tokens:
///   - "Black" was labeled with Purple's hex (#5041AB)
///   - "Gold" was labeled "FFB432" without a leading '#'
/// The values below approximate the actual swatches shown in the mockup.
/// Swap them for the real hex codes once confirmed with the designer.
abstract class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------
  // Primary
  // ---------------------------------------------------------------------

  /// "Daisy Bush" — primary brand blue. Main CTA color.
  static const Color daisyBush = Color(0xFF4169E0);

  /// Primary orange — used for warnings / secondary accents.
  static const Color orange = Color(0xFFF15223);

  /// Primary purple — used for the active tab bar pill, gradients.
  static const Color purple = Color(0xFF5041AB);

  // ---------------------------------------------------------------------
  // Secondary
  // ---------------------------------------------------------------------

  /// Near-black, used for surfaces like the bottom tab bar.
  /// (Design file mislabeled this with Purple's hex — using the actual
  /// near-black swatch shown instead.)
  static const Color black = Color(0xFF0B0B14);

  /// Gold — used for warning/attention accents (e.g. "app having problems").
  static const Color gold = Color(0xFFFFB432);

  /// Cyan — secondary accent.
  static const Color cyan = Color(0xFF69E0C7);

  /// Light purple — secondary accent, brighter than primary purple.
  static const Color lightPurple = Color(0xFF8B2FF5);

  /// Pink — used for destructive/error accents (e.g. "Sign In Failed").
  static const Color pink = Color(0xFFFF7D7D);

  /// Green — used for success accents.
  static const Color green = Color(0xFF65CF58);

  // ---------------------------------------------------------------------
  // Neutrals (derived — not explicit swatches in the spec, but needed
  // for surfaces, borders, disabled states, and body text)
  // ---------------------------------------------------------------------

  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF7F7F9);
  static const Color border = Color(0xFFE3E3E8);
  static const Color textPrimary = Color(0xFF15151F);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textDisabled = Color(0xFFC6C6C8);
  static const Color divider = Color(0xFFC6C6C8);

  // ---------------------------------------------------------------------
  // Semantic aliases
  // ---------------------------------------------------------------------

  static const Color primary = daisyBush;
  static const Color secondary = purple;
  static const Color error = pink;
  static const Color warning = gold;
  static const Color success = green;
  static const Color info = cyan;

  /// Disabled fill for primary buttons — a light tint of [daisyBush].
  static const Color primaryDisabled = Color(0xFFC7D3F5);

  /// Tint scales (5 steps, light → base) matching the swatch strips shown
  /// under each primary/secondary color card in the design file.
  static const List<Color> daisyBushTints = [
    Color(0xFF4169E0),
    Color(0xFF7C97E8),
    Color(0xFFA9BBEF),
    Color(0xFFD1DBF6),
    Color(0xFFEFF2FC),
  ];

  static const List<Color> orangeTints = [
    Color(0xFFF15223),
    Color(0xFFF37F5C),
    Color(0xFFF7AB90),
    Color(0xFFFBD3C4),
    Color(0xFFFDEEE7),
  ];

  static const List<Color> purpleTints = [
    Color(0xFF5041AB),
    Color(0xFF8378C0),
    Color(0xFFAAA2D3),
    Color(0xFFD2CDE9),
    Color(0xFFF0EEF8),
  ];
}
