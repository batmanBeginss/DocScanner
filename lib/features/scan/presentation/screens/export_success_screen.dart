import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';

/// Shown right after a PDF finishes saving. Kept minimal — done.svg is
/// already a complete, colorful checkmark graphic on its own, so nothing
/// is drawn around or tinted on top of it, per feedback.
class ExportSuccessScreen extends StatelessWidget {
  const ExportSuccessScreen({
    super.key,
    required this.fileName,
    required this.filePath,
    required this.onSessionComplete,
  });

  final String fileName;
  final String filePath;

  /// Called after "Back to Home" finishes navigating — lets
  /// MainShellScreen switch back to the Home tab.
  final VoidCallback onSessionComplete;

  Future<void> _share(BuildContext context) async {
    final file = File(filePath);
    if (!await file.exists()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File not found on disk.')),
      );
      return;
    }
    await Share.shareXFiles([XFile(filePath)], text: fileName);
  }

  void _backToHome(BuildContext context) {
    // Uses THIS screen's own (still-alive) context — the previous bug
    // was capturing SavePdfScreen's context, which pushReplacement had
    // already disposed by the time this button was tapped.
    Navigator.of(context).popUntil((route) => route.isFirst);
    onSessionComplete();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.done, size: 140),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'PDF Saved!',
                textAlign: TextAlign.center,
                style: AppTypography.title2.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You can now share files with others',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: 'Share', onPressed: () => _share(context)),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Back to Home',
                variant: AppButtonVariant.secondary,
                onPressed: () => _backToHome(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}