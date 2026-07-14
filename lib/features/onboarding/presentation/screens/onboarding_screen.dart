import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/animations/scanning_document_animation.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../domain/usecases/complete_onboarding.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  Future<void> _onGetStarted(BuildContext context) async {
    await sl<CompleteOnboarding>().call(const NoParams());
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    late final AnimationController _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Expanded(
                flex: 5,
                child: Center(
                  child:  AnimatedBuilder(
                    animation: _scanLineController,
                    builder: (context, child) => ScanningDocumentAnimation(
                      scanLineValue: _scanLineController.value,
                      tileSize: 220,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Scan, crop & save\nin seconds.',
                textAlign: TextAlign.center,
                style: AppTypography.title1.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Capture multiple pages, auto-align the edges, apply a filter, and save it all as one clean PDF.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: colors.textSecondary),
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