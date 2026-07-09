import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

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

  static const double _barHeight = 64;
  static const double _scanButtonSize = 64;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
      child: SizedBox(
        height: _barHeight + (_scanButtonSize - _barHeight) / 2,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: _barHeight,
              decoration: BoxDecoration(
                color: AppColors.black,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavIcon(
                    icon: Icons.home_rounded,
                    isSelected: currentIndex == 0,
                    onTap: onHomeTap,
                  ),
                  const SizedBox(width: _scanButtonSize),
                  _NavIcon(
                    icon: Icons.settings_outlined,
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
  const _NavIcon({required this.icon, required this.isSelected, required this.onTap});

  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Icon(
          icon,
          size: AppSizes.iconLg,
          color: isSelected ? AppColors.white : AppColors.textSecondary,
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
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.daisyBush.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.document_scanner_outlined,
          size: AppSizes.iconLg,
          color: AppColors.white,
        ),
      ),
    );
  }
}