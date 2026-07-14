import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/file_size_formatter.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../documents/domain/entities/document.dart';

class DocumentTile extends StatelessWidget {
  const DocumentTile({super.key, required this.document, required this.onTap});

  final Document document;
  final VoidCallback onTap;

  String _formattedMeta() {
    final now = DateTime.now();
    final isToday = now.year == document.createdAt.year &&
        now.month == document.createdAt.month &&
        now.day == document.createdAt.day;
    final hour = document.createdAt.hour.toString().padLeft(2, '0');
    final minute = document.createdAt.minute.toString().padLeft(2, '0');
    final datePart = isToday ? 'Today' : '${document.createdAt.month}/${document.createdAt.day}';
    final pagePart = '${document.pageCount} page${document.pageCount == 1 ? '' : 's'}';
    return '$datePart  •  $hour:$minute  •  $pagePart  •  ${formatFileSize(document.sizeBytes)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.lightPurple.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: AppIcon(AppIcons.pdf, size: AppSizes.iconLg, color: AppColors.lightPurple),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: AppTypography.headline.copyWith(color: colors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(_formattedMeta(), style: AppTypography.footnote.copyWith(color: colors.textSecondary)),
                ],
              ),
            ),
            Transform.rotate(
              angle: 3.14159, // 180° — back.svg (points left) now points right
              child: AppIcon(AppIcons.back, size: AppSizes.iconMd, color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}