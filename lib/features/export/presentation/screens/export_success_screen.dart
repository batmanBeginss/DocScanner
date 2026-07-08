import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../documents/domain/entities/export_format.dart';
import '../providers/export_provider.dart';
import 'share_screen.dart';

class ExportSuccessScreen extends StatelessWidget {
  const ExportSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExportProvider>();

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(top: 4, left: 24, child: _dot(8)),
                    Positioned(top: 14, right: 10, child: _dot(10)),
                    Positioned(bottom: 4, left: 10, child: _dot(8)),
                    Positioned(bottom: 14, right: 30, child: _dot(8)),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(color: AppColors.daisyBush, shape: BoxShape.circle),
                      child: const Icon(Icons.check, color: AppColors.white, size: 48),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Export ${provider.format.label} Success!',
                style: AppTypography.title2.copyWith(color: AppColors.white, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You can now share files with others',
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Share',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(value: provider, child: const ShareScreen()),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Back to Home',
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.daisyBush, shape: BoxShape.circle),
    );
  }
}