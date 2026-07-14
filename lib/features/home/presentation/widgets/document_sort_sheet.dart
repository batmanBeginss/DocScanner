import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import 'document_sort_bar.dart';

/// Shows the sort-options bottom sheet. Text-only rows (no icons), the
/// selected option highlighted with the brand color and a check mark.
/// Returns the chosen option, or null if dismissed without a change.
Future<DocumentSortOption?> showDocumentSortSheet(
    BuildContext context, {
      required DocumentSortOption current,
    }) {
  return showModalBottomSheet<DocumentSortOption>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => _DocumentSortSheet(current: current),
  );
}

class _DocumentSortSheet extends StatelessWidget {
  const _DocumentSortSheet({required this.current});
  final DocumentSortOption current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  'Sort by',
                  style: AppTypography.footnote.copyWith(color: colors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
              Divider(height: 1, color: colors.divider),
              ...DocumentSortOption.values.map((option) {
                final isLast = option == DocumentSortOption.values.last;
                final isSelected = option == current;
                return Column(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.label,
                                style: AppTypography.body.copyWith(
                                  color: isSelected ? AppColors.daisyBush : colors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                            if (isSelected) const Icon(Icons.check, color: AppColors.daisyBush, size: AppSizes.iconMd),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast) Divider(height: 1, color: colors.divider),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}