import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../documents/domain/entities/document.dart';

class DocumentTile extends StatelessWidget {
  const DocumentTile({super.key, required this.document, required this.onTap});

  final Document document;
  final VoidCallback onTap;

  Color get _iconBackground {
    switch (document.type) {
      case DocumentType.pdf:
        return AppColors.purple;
      case DocumentType.image:
        return AppColors.cyan;
      case DocumentType.doc:
        return AppColors.gold;
    }
  }

  IconData get _icon {
    switch (document.type) {
      case DocumentType.pdf:
        return Icons.description_outlined;
      case DocumentType.image:
        return Icons.image_outlined;
      case DocumentType.doc:
        return Icons.insert_drive_file_outlined;
    }
  }

  String get _formattedTime {
    final now = DateTime.now();
    final isToday = now.year == document.createdAt.year &&
        now.month == document.createdAt.month &&
        now.day == document.createdAt.day;
    final hour = document.createdAt.hour.toString().padLeft(2, '0');
    final minute = document.createdAt.minute.toString().padLeft(2, '0');
    return '${isToday ? 'Today' : '${document.createdAt.month}/${document.createdAt.day}'}  •  $hour : $minute';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: _iconBackground, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Icon(_icon, color: AppColors.white, size: AppSizes.iconMd),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  style: AppTypography.headline.copyWith(color: AppColors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(_formattedTime, style: AppTypography.footnote.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(Icons.arrow_forward, size: AppSizes.iconSm, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}