import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Floating "2/8" page counter, positioned top-left over the editor
/// content. Theme-reactive to match whichever screen it sits on.
class PageIndicatorBadge extends StatelessWidget {
  const PageIndicatorBadge({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        '$current/$total',
        style: AppTypography.footnote.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
      ),
    );
  }
}