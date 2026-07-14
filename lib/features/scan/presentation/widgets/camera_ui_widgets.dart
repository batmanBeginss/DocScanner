import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';

class ViewfinderCorners extends StatelessWidget {
  const ViewfinderCorners({super.key});
  static const double _len = 32;
  static const double _thickness = 3;
  static const Color _color = AppColors.white;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(top: 0, left: 0, child: _corner(top: true, left: true)),
        Positioned(top: 0, right: 0, child: _corner(top: true, left: false)),
        Positioned(bottom: 0, left: 0, child: _corner(top: false, left: true)),
        Positioned(bottom: 0, right: 0, child: _corner(top: false, left: false)),
      ],
    );
  }

  Widget _corner({required bool top, required bool left}) {
    return Container(
      width: _len,
      height: _len,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          bottom: !top ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          left: left ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          right: !left ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(12) : Radius.zero,
          topRight: top && !left ? const Radius.circular(12) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(12) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(12) : Radius.zero,
        ),
      ),
    );
  }
}

class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.isCapturing, required this.onTap});
  final bool isCapturing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCapturing ? null : onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.daisyBush,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2)],
        ),
        child: isCapturing
            ? const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
            : Center(child: AppIcon(AppIcons.camera, size: 32, color: AppColors.white)),
      ),
    );
  }
}

class CameraBottomAction extends StatelessWidget {
  const CameraBottomAction({super.key, required this.iconAsset, required this.label, required this.onTap});
  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Center(child: AppIcon(iconAsset, size: AppSizes.iconMd, color: AppColors.white)),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption1.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }
}

class CameraPermissionDeniedView extends StatelessWidget {
  const CameraPermissionDeniedView({super.key, required this.onOpenSettings});
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text('Camera access is off', style: AppTypography.title3.copyWith(color: AppColors.white)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'QuickScan needs camera access to scan documents. Enable it in Settings to continue.',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Open Settings', onPressed: onOpenSettings),
          ],
        ),
      ),
    );
  }
}

class CameraCenteredMessage extends StatelessWidget {
  const CameraCenteredMessage({super.key, required this.icon, required this.message, this.showSpinner = false});
  final IconData icon;
  final String message;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSpinner) const CircularProgressIndicator(color: AppColors.daisyBush) else Icon(icon, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(message, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}