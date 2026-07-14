import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

extension _PdfQualityLabel on PdfQuality {
  String get label {
    switch (this) {
      case PdfQuality.low:
        return 'Low';
      case PdfQuality.medium:
        return 'Medium';
      case PdfQuality.high:
        return 'High';
    }
  }

  String get description {
    switch (this) {
      case PdfQuality.low:
        return 'Smaller file size';
      case PdfQuality.medium:
        return 'Balanced size and clarity';
      case PdfQuality.high:
        return 'Best clarity, larger file size';
    }
  }
}

class PdfQualitySelector extends StatelessWidget {
  const PdfQualitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = context.watch<SettingsProvider>();

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: PdfQuality.values.map((quality) {
          final isLast = quality == PdfQuality.values.last;
          final isSelected = provider.pdfQuality == quality;

          return Column(
            children: [
              InkWell(
                onTap: () => provider.setPdfQuality(quality),
                borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(AppRadius.md)) : BorderRadius.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: isSelected ? AppColors.daisyBush : colors.border, width: 2),
                          color: isSelected ? AppColors.daisyBush : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, size: 14, color: AppColors.white)
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              quality.label,
                              style: AppTypography.body.copyWith(
                                color: colors.textPrimary,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                            Text(quality.description, style: AppTypography.caption1.copyWith(color: colors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast) Divider(height: 1, color: colors.divider, indent: AppSpacing.md, endIndent: AppSpacing.md),
            ],
          );
        }).toList(),
      ),
    );
  }
}