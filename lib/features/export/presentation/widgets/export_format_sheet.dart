import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../documents/domain/entities/export_format.dart';

Future<ExportFormat?> showExportFormatSheet(BuildContext context) {
  return showModalBottomSheet<ExportFormat>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => const _ExportFormatSheet(),
  );
}

class _ExportFormatSheet extends StatelessWidget {
  const _ExportFormatSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text(
                      'What format you want to save?',
                      style: AppTypography.footnote.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'PDF', ExportFormat.pdf),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'TEXT', ExportFormat.text),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'JPEG', ExportFormat.jpeg),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: _option(context, 'Cancel', null, isCancel: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, String label, ExportFormat? format, {bool isCancel = false}) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(format),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.headline.copyWith(
            color: isCancel ? AppColors.pink : AppColors.daisyBush,
            fontWeight: isCancel ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}