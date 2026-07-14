import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Placeholder privacy policy content — no real policy has been written
/// yet. Swap the body text below for the actual policy once it exists,
/// or replace this whole screen with a `url_launcher` call out to a
/// hosted policy page if you'd rather keep it outside the app.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        title: Text('Privacy Policy', style: AppTypography.title3.copyWith(color: colors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This is placeholder text — QuickScan doesn\'t have a published '
                  'privacy policy yet. Replace this screen\'s content with your '
                  'real policy before release.',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('What QuickScan stores', style: AppTypography.headline.copyWith(color: colors.textPrimary)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'All scanned documents, page images, and settings are stored '
                  'locally on your device. Nothing is uploaded to a server — '
                  'this app currently has no backend or cloud sync.',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Camera & photo access', style: AppTypography.headline.copyWith(color: colors.textPrimary)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Camera access is used only to capture document pages. Photo '
                  'library access is used only when you choose to import an '
                  'existing image.',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}