import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../widgets/pdf_quality_selector.dart';
import '../widgets/privacy_policy_screen.dart';
import '../widgets/settings_action_tile.dart';
import '../widgets/theme_toggle.dart';


class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openPrivacyPolicy(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
    );
  }

  Future<void> _rateApp(BuildContext context) async {
    // Placeholder store URL — replace with the real Play Store / App
    // Store listing once QuickScan is actually published.
    final uri = Uri.parse('https://play.google.com/store/apps/details?id=com.example.docscanner');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the app store.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Settings', style: AppTypography.title1.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AppSpacing.lg),

          _SectionLabel('Appearance'),
          const ThemeToggle(),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel('PDF Quality'),
          const PdfQualitySelector(),

          const SizedBox(height: AppSpacing.lg),
          _SectionLabel('About'),
          SettingsActionTile(
            iconAsset: AppIcons.privacy,
            iconColor: colors.textPrimary,
            label: 'Privacy Policy',
            onTap: () => _openPrivacyPolicy(context),
          ),
          const SizedBox(height: AppSpacing.xs),
          SettingsActionTile(
            iconAsset: AppIcons.rate,
            iconColor: colors.textPrimary,
            label: 'Rate App',
            onTap: () => _rateApp(context),
          ),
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