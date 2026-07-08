import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/export_provider.dart';

/// NOTE: Snapchat/Whatsapp/Instagram icons below use generic Material
/// icons as stand-ins — swap in real brand icons (e.g. via the
/// font_awesome_flutter package) when you're ready. Functionally, "Copy
/// Link" copies the share link, the other three open the OS share sheet
/// pre-filled with the link (true one-tap-into-that-specific-app sharing
/// needs each platform's own SDK, which is a bigger addition).
class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  Future<void> _copyLink(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link copied'), backgroundColor: AppColors.black),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExportProvider>();
    final link = provider.shareLink;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(backgroundColor: AppColors.black, foregroundColor: AppColors.white, elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(AppRadius.lg)),
                child: QrImageView(data: link, size: 200, backgroundColor: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Share your file Now!', style: AppTypography.title3.copyWith(color: AppColors.white)),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _shareIcon(context, Icons.link, 'Copy Link', () => _copyLink(context, link)),
                  _shareIcon(context, Icons.camera_alt_outlined, 'Snapchat', () => Share.share(link)),
                  _shareIcon(context, Icons.chat_bubble_outline, 'Whatsapp', () => Share.share(link)),
                  _shareIcon(context, Icons.camera_outlined, 'Instagram', () => Share.share(link)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shareIcon(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.white),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption1.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}