import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/file_size_formatter.dart';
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: const Icon(Icons.description_outlined, color: AppColors.white, size: AppSizes.iconMd),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: AppTypography.headline.copyWith(color: context.colors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(_formattedMeta(), style: AppTypography.footnote.copyWith(color: context.colors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.colors.textSecondary, size: AppSizes.iconMd),
          ],
        ),
      ),
    );
  }
}