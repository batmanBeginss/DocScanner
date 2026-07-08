import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../domain/usecases/complete_onboarding.dart';

/// Second screen in the flow — shown once, the first time the app is
/// opened. "Get Started" persists the flag via [CompleteOnboarding] so the
/// splash screen skips straight to Home on future launches.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _onGetStarted(BuildContext context) async {
    await sl<CompleteOnboarding>().call(const NoParams());
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const Expanded(flex: 5, child: _ScanPreviewMockup()),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Fast & accurate\nScanner!',
                textAlign: TextAlign.center,
                style: AppTypography.title1.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Save to PDF, export to the cloud, or send directly to email.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Get Started', onPressed: () => _onGetStarted(context)),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simplified stand-in for the phone-mockup illustration in the design.
/// Flagged as a placeholder — swap for the real illustration/Lottie asset
/// when it's exported from the design file.
class _ScanPreviewMockup extends StatelessWidget {
  const _ScanPreviewMockup();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            margin: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8)),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xxxl),
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(
                colors: [AppColors.daisyBush, AppColors.lightPurple],
              ),
              boxShadow: [
                BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.6), blurRadius: 10, spreadRadius: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
