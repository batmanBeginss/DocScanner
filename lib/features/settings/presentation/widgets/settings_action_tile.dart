import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/icons/app_icon.dart';

/// A tappable row with an icon in a tinted circle, a label, and a chevron
/// — used for Privacy Policy and Rate App.
class SettingsActionTile extends StatelessWidget {
  const SettingsActionTile({
    super.key,
    required this.iconAsset,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              // The fix: color: colors.textPrimary tints the icon dark in
              // light mode / light in dark mode, instead of rendering its
              // native white fill (which was invisible on a light
              // background).
              child: Center(child: AppIcon(iconAsset, size: AppSizes.iconMd, color: colors.textPrimary)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(label, style: AppTypography.body.copyWith(color: colors.textPrimary)),
            ),
            Icon(Icons.chevron_right, size: AppSizes.iconMd, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}