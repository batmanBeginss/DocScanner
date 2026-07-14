import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../icons/app_icon.dart';

/// Floating rectangular nav bar (moderate corner radius, not a pill) with
/// a soft brand-color shadow. Theme-reactive — surface/border adapt to
/// light/dark, only the center Scan button stays fixed brand-blue in both
/// modes. The center button is deliberately larger than Home/Settings.
class AppBottomTabBar extends StatelessWidget {
  const AppBottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onHomeTap,
    required this.onScanTap,
    required this.onSettingsTap,
  });

  final int currentIndex;
  final VoidCallback onHomeTap;
  final VoidCallback onScanTap;
  final VoidCallback onSettingsTap;

  static const double _barHeight = 60;
  static const double _scanButtonSize = 73;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: SizedBox(
        height: _barHeight + (_scanButtonSize - _barHeight) / 2,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: _barHeight,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: colors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.daisyBush.withValues(alpha: 0.22),
                    blurRadius: 24,
                    spreadRadius: -4,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavIcon(
                    assetName: AppIcons.home,
                    isSelected: currentIndex == 0,
                    onTap: onHomeTap,
                  ),
                  const SizedBox(width: _scanButtonSize), // reserve space for the center button
                  _NavIcon(
                    assetName: AppIcons.settings,
                    isSelected: currentIndex == 2,
                    onTap: onSettingsTap,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: _ScanButton(onTap: onScanTap),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.assetName, required this.isSelected, required this.onTap});

  final String assetName;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AppIcon(
          assetName,
          size: AppSizes.iconLg,
          color: isSelected ? AppColors.daisyBush : colors.textSecondary,
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppBottomTabBar._scanButtonSize,
        height: AppBottomTabBar._scanButtonSize,
        decoration: BoxDecoration(
          color: AppColors.daisyBush,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: AppColors.daisyBush.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: -2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AppIcon(AppIcons.scanIcon, size: AppSizes.iconLg + 8, color: AppColors.white),
        ),
      ),
    );
  }
}