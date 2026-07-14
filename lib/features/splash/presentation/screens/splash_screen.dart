import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/animations/scanning_document_animation.dart';
import '../../../onboarding/domain/usecases/get_onboarding_status.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const Duration _minSplashDuration = Duration(milliseconds: 2200);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _minSplashDuration,
  )..forward();

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack)),
  );

  late final Animation<double> _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.25, 1.0, curve: Curves.easeInOut)),
  );

  @override
  void initState() {
    super.initState();
    _resolveNextRoute();
  }

  Future<void> _resolveNextRoute() async {
    final results = await Future.wait<dynamic>([
      Future<dynamic>.delayed(_minSplashDuration),
      sl<GetOnboardingStatus>().call(const NoParams()),
    ]);

    if (!mounted) return;

    final onboardingResult = results[1] as Either<Failure, bool>;
    final hasCompletedOnboarding = onboardingResult.fold(
          (Failure _) => false,
          (bool completed) => completed,
    );

    Navigator.of(context).pushReplacementNamed(
      hasCompletedOnboarding ? AppRoutes.home : AppRoutes.onboarding,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    late final Animation<double> _scanLine = Tween<double>(begin: 0.1, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.25, 1.0, curve: Curves.easeInOut)),
    );

    return Scaffold(
      backgroundColor: colors.background,
      body: Center(
        child: FadeTransition(
          opacity: _logoFade,
          child: ScaleTransition(
            scale: _logoScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 AnimatedBuilder(
                    animation: _scanLine,
                    builder: (context, child) => ScanningDocumentAnimation(scanLineValue: _scanLine.value),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'QuickScan',
                  style: AppTypography.title1.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}