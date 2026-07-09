import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

enum DocumentAction { share, exportPdf, edit, delete }

Future<DocumentAction?> showDocumentActionSheet(BuildContext context) {
  return showModalBottomSheet<DocumentAction>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => const _DocumentActionSheet(),
  );
}

class _DocumentActionSheet extends StatelessWidget {
  const _DocumentActionSheet();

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
                  _option(context, 'SHARE', DocumentAction.share, color: AppColors.daisyBush),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'EXPORT PDF', DocumentAction.exportPdf, color: AppColors.daisyBush),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'EDIT', DocumentAction.edit, color: AppColors.daisyBush),
                  const Divider(height: 1, color: AppColors.divider),
                  _option(context, 'DELETE', DocumentAction.delete, color: AppColors.pink),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    'Cancel',
                    textAlign: TextAlign.center,
                    style: AppTypography.headline.copyWith(color: AppColors.pink, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, String label, DocumentAction action, {required Color color}) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(action),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.headline.copyWith(color: color, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}