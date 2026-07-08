import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Returns the new title, or null if cancelled.
Future<String?> showRenameDocumentDialog(BuildContext context, {required String currentTitle}) {
  final controller = TextEditingController(text: currentTitle);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text('Rename Document', style: AppTypography.title3.copyWith(color: AppColors.white)),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: AppTypography.body.copyWith(color: AppColors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.white.withValues(alpha: 0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(controller.text.trim()),
          child: Text('Save', style: AppTypography.body.copyWith(color: AppColors.daisyBush, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}