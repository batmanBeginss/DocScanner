import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/providers/theme_mode_provider.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Settings', style: AppTypography.title1.copyWith(color: context.colors.textPrimary)),
          const SizedBox(height: AppSpacing.lg),

          _SectionLabel('Appearance'),
          const _ThemeModeSelector(),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel('PDF Quality'),
          const _PdfQualitySelector(),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel('Image Quality'),
          const _ImageQualitySelector(),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel('Default Scan Filter'),
          const _DefaultFilterSelector(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        style: AppTypography.footnote.copyWith(color: context.colors.textSecondary, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.isSelected, required this.onTap, this.showDivider = true});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: AppTypography.body.copyWith(color: context.colors.textPrimary)),
                ),
                if (isSelected) const Icon(Icons.check, color: AppColors.daisyBush, size: AppSizes.iconMd),
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: context.colors.divider),
      ],
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ThemeModeProvider>();
    final options = {
      AppThemeMode.light: 'Light',
      AppThemeMode.dark: 'Dark',
      AppThemeMode.system: 'System',
    };

    return _SettingsCard(
      children: options.entries.map((entry) {
        final isLast = entry.key == options.keys.last;
        return _OptionTile(
          label: entry.value,
          isSelected: provider.mode == entry.key,
          onTap: () => provider.setMode(entry.key),
          showDivider: !isLast,
        );
      }).toList(),
    );
  }
}

class _PdfQualitySelector extends StatelessWidget {
  const _PdfQualitySelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final options = {
      PdfQuality.low: 'Low',
      PdfQuality.medium: 'Medium',
      PdfQuality.high: 'High',
    };

    return _SettingsCard(
      children: options.entries.map((entry) {
        final isLast = entry.key == options.keys.last;
        return _OptionTile(
          label: entry.value,
          isSelected: provider.pdfQuality == entry.key,
          onTap: () => provider.setPdfQuality(entry.key),
          showDivider: !isLast,
        );
      }).toList(),
    );
  }
}

class _ImageQualitySelector extends StatelessWidget {
  const _ImageQualitySelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final options = {
      ImageQuality.low: 'Low',
      ImageQuality.medium: 'Medium',
      ImageQuality.high: 'High',
    };

    return _SettingsCard(
      children: options.entries.map((entry) {
        final isLast = entry.key == options.keys.last;
        return _OptionTile(
          label: entry.value,
          isSelected: provider.imageQuality == entry.key,
          onTap: () => provider.setImageQuality(entry.key),
          showDivider: !isLast,
        );
      }).toList(),
    );
  }
}

class _DefaultFilterSelector extends StatelessWidget {
  const _DefaultFilterSelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final options = {
      DefaultScanFilter.original: 'Original',
      DefaultScanFilter.auto: 'Auto',
      DefaultScanFilter.blackAndWhite: 'Black & White',
      DefaultScanFilter.grayscale: 'Grayscale',
      DefaultScanFilter.colorEnhance: 'Color Enhance',
    };

    return _SettingsCard(
      children: options.entries.map((entry) {
        final isLast = entry.key == options.keys.last;
        return _OptionTile(
          label: entry.value,
          isSelected: provider.defaultFilter == entry.key,
          onTap: () => provider.setDefaultFilter(entry.key),
          showDivider: !isLast,
        );
      }).toList(),
    );
  }
}