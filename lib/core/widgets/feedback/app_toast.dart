import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_typography.dart';

enum AppToastType { error, success, warning }

/// Small dismissible status card matching the "Sign In Failed" /
/// "The app is having problems" toasts in Components.png.
class AppToast extends StatelessWidget {
  const AppToast({
    super.key,
    required this.message,
    required this.type,
    this.onDismiss,
  });

  final String message;
  final AppToastType type;
  final VoidCallback? onDismiss;

  Color get _accentColor {
    switch (type) {
      case AppToastType.error:
        return AppColors.pink;
      case AppToastType.success:
        return AppColors.green;
      case AppToastType.warning:
        return AppColors.gold;
    }
  }

  IconData get _icon {
    switch (type) {
      case AppToastType.error:
        return Icons.close_rounded;
      case AppToastType.success:
        return Icons.check_rounded;
      case AppToastType.warning:
        return Icons.priority_high_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(color: _accentColor, shape: BoxShape.circle),
            child: Icon(_icon, size: 12, color: AppColors.white),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(message, style: AppTypography.footnote.copyWith(color: AppColors.white)),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(Icons.close, size: AppSizes.iconSm, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Balance/summary card matching the "$2,453.01" card in Components.png.
class AppBalanceCard extends StatelessWidget {
  const AppBalanceCard({
    super.key,
    required this.amount,
    required this.name,
    required this.reference,
  });

  final String amount;
  final String name;
  final String reference;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.black, AppColors.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(amount, style: AppTypography.headline.copyWith(color: AppColors.white)),
              const CircleAvatar(radius: 4, backgroundColor: AppColors.daisyBush),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(name, style: AppTypography.caption1.copyWith(color: AppColors.textSecondary)),
          Text(reference, style: AppTypography.caption2.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
