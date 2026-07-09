import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';

enum DocumentSortOption { date, name, size }

extension DocumentSortOptionX on DocumentSortOption {
  String get label {
    switch (this) {
      case DocumentSortOption.date:
        return 'Date';
      case DocumentSortOption.name:
        return 'Name';
      case DocumentSortOption.size:
        return 'Size';
    }
  }
}

class DocumentSearchSortBar extends StatelessWidget {
  const DocumentSearchSortBar({
    super.key,
    required this.searchController,
    required this.sortOption,
    required this.onSortChanged,
  });

  final TextEditingController searchController;
  final DocumentSortOption sortOption;
  final ValueChanged<DocumentSortOption> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSearchField(controller: searchController, hintText: 'Search your document'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text('Sort by', style: AppTypography.footnote.copyWith(color: context.colors.textSecondary)),
            const SizedBox(width: AppSpacing.xs),
            ...DocumentSortOption.values.map(
                  (option) => Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: _SortChip(
                  label: option.label,
                  isSelected: sortOption == option,
                  onTap: () => onSortChanged(option),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.daisyBush : context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppTypography.caption1.copyWith(
            color: isSelected ? AppColors.white : context.colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}