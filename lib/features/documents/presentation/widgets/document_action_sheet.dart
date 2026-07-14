import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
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
    final colors = context.colors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Document Options', style: AppTypography.footnote.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSpacing.md),
              // Same circular-icon-with-label pattern as the filter
              // presets on the scan Filter screen, so this sheet and that
              // screen feel like the same design system.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // _ActionOption(
                  //   icon: Icons.ios_share_outlined,
                  //   label: 'Share',
                  //   color: AppColors.daisyBush,
                  //   onTap: () => Navigator.of(context).pop(DocumentAction.share),
                  // ),
                  _ActionOption(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'Export',
                    color: AppColors.daisyBush,
                    onTap: () => Navigator.of(context).pop(DocumentAction.exportPdf),
                  ),
                  _ActionOption(
                    icon: Icons.edit_outlined,
                    label: 'Rename',
                    color: AppColors.daisyBush,
                    onTap: () => Navigator.of(context).pop(DocumentAction.edit),
                  ),
                  _ActionOption(
                    icon: Icons.delete_outline,
                    label: 'Delete',
                    color: AppColors.pink,
                    onTap: () => Navigator.of(context).pop(DocumentAction.delete),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.border),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('Cancel', style: AppTypography.buttonMedium.copyWith(color: colors.textPrimary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionOption extends StatelessWidget {
  const _ActionOption({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
              color: color.withValues(alpha: 0.1),
            ),
            child: Icon(icon, color: color, size: AppSizes.iconMd),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption2.copyWith(color: colors.textPrimary)),
        ],
      ),
    );
  }
}