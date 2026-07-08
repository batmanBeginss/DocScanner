/// Spacing scale — 4pt base grid. Use these instead of magic numbers so
/// every screen stays visually consistent.
abstract class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
  static const double xxxl = 56;
}

/// Corner radius scale, matched to the rounded cards/buttons/inputs seen
/// throughout Components.png (pill buttons, rounded input fields, the
/// rounded bottom tab bar).
abstract class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// Fixed component heights so buttons/inputs line up regardless of which
/// screen they're placed on.
abstract class AppSizes {
  AppSizes._();

  static const double buttonLarge = 52;
  static const double buttonMedium = 44;
  static const double buttonSmall = 36;

  static const double inputField = 52;
  static const double otpBox = 48;

  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  static const double tabBarHeight = 64;
}
