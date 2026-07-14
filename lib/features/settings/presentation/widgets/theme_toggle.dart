import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_mode_provider.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Simple two-way Light/Dark segmented toggle. The provider also supports
/// a "system" mode, but per the current design only Light/Dark are
/// exposed in the UI — picking either here always sets an explicit mode.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<ThemeModeProvider>();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          _Segment(
            label: 'Light',
            icon: Icons.light_mode_outlined,
            isSelected: provider.mode == AppThemeMode.light,
            onTap: () => provider.setMode(AppThemeMode.light),
          ),
          _Segment(
            label: 'Dark',
            icon: Icons.dark_mode_outlined,
            isSelected: provider.mode == AppThemeMode.dark,
            onTap: () => provider.setMode(AppThemeMode.dark),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.icon, required this.isSelected, required this.onTap});

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.daisyBush : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppSizes.iconSm, color: isSelected ? AppColors.white : colors.textSecondary),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                label,
                style: AppTypography.buttonSmall.copyWith(
                  color: isSelected ? AppColors.white : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}