import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonSize { large, medium, small }

/// A single button widget covering every state shown in Components.png:
/// Primary/Secondary variants, Large/Medium/Small sizes, with an optional
/// leading icon, and a disabled state (pass [onPressed] as null).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;

  /// Whether the button stretches to fill available width (default) or
  /// hugs its content.
  final bool expand;

  bool get _isDisabled => onPressed == null || isLoading;

  double get _height {
    switch (size) {
      case AppButtonSize.large:
        return AppSizes.buttonLarge;
      case AppButtonSize.medium:
        return AppSizes.buttonMedium;
      case AppButtonSize.small:
        return AppSizes.buttonSmall;
    }
  }

  TextStyle get _textStyle {
    switch (size) {
      case AppButtonSize.large:
        return AppTypography.buttonLarge;
      case AppButtonSize.medium:
        return AppTypography.buttonMedium;
      case AppButtonSize.small:
        return AppTypography.buttonSmall;
    }
  }

  double get _iconSize {
    switch (size) {
      case AppButtonSize.large:
        return AppSizes.iconMd;
      case AppButtonSize.medium:
        return AppSizes.iconSm;
      case AppButtonSize.small:
        return AppSizes.iconSm;
    }
  }

  double get _horizontalPadding {
    switch (size) {
      case AppButtonSize.large:
        return AppSpacing.lg;
      case AppButtonSize.medium:
        return AppSpacing.md;
      case AppButtonSize.small:
        return AppSpacing.sm;
    }
  }

  Color get _backgroundColor {
    if (variant == AppButtonVariant.secondary) return AppColors.white;
    if (_isDisabled) return AppColors.primaryDisabled;
    return AppColors.daisyBush;
  }

  Color get _foregroundColor {
    if (variant == AppButtonVariant.secondary) {
      return _isDisabled ? AppColors.textDisabled : AppColors.textPrimary;
    }
    return AppColors.white;
  }

  Border? get _border {
    if (variant != AppButtonVariant.secondary) return null;
    return Border.all(
      color: _isDisabled ? AppColors.border : AppColors.border,
      width: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_foregroundColor),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: _iconSize, color: _foregroundColor),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            style: _textStyle.copyWith(color: _foregroundColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return SizedBox(
      height: _height,
      width: expand ? double.infinity : null,
      child: Material(
        color: _backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: _border?.top ?? BorderSide.none,
        ),
        child: InkWell(
          onTap: _isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
