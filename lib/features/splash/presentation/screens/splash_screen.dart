import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart' hide State;
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../onboarding/domain/usecases/get_onboarding_status.dart';

/// First screen shown on app launch. Plays a short scan animation, then
/// checks onboarding status and routes to Onboarding or Home accordingly.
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

  late final Animation<double> _scanLine = Tween<double>(begin: 0.15, end: 0.85).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.25, 0.9, curve: Curves.easeInOut)),
  );

  @override
  void initState() {
    super.initState();
    _resolveNextRoute();
  }

  Future<void> _resolveNextRoute() async {
    // Run the minimum splash time and the onboarding-status lookup in
    // parallel so a fast local read doesn't cut the animation short, and a
    // slow one doesn't make the splash feel stuck.
    final results = await Future.wait<dynamic>([
      Future<dynamic>.delayed(_minSplashDuration),
      sl<GetOnboardingStatus>().call(const NoParams()),
    ]);

    if (!mounted) return;

    final onboardingResult = results[1] as Either<Failure, bool>;
    final hasCompletedOnboarding = onboardingResult.fold(
      (Failure _) => false, // on failure, safest default is to show onboarding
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
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _SplashBackground(),
          Center(
            child: FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _scanLine,
                      builder: (context, child) => _AppIcon(scanLinePosition: _scanLine.value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'QuickScan',
                      style: AppTypography.title1.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackground extends StatelessWidget {
  const _SplashBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.black),
      child: Stack(
        children: [
          // Soft blue glow, top-right — matches the design's ambient light.
          Positioned(
            top: -120,
            right: -80,
            child: _Glow(color: AppColors.daisyBush.withValues(alpha: 0.35), size: 320),
          ),
          // Softer secondary glow, lower-left.
          Positioned(
            bottom: 40,
            left: -100,
            child: _Glow(color: AppColors.purple.withValues(alpha: 0.18), size: 260),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

/// The rounded app-icon tile with a document glyph and an animated
/// horizontal "scan line" sweeping through it.
class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.scanLinePosition});

  /// 0.0 (top of the icon) .. 1.0 (bottom of the icon)
  final double scanLinePosition;

  static const double _tileSize = 112;
  static const double _docWidth = 64;
  static const double _docHeight = 80;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _tileSize,
      height: _tileSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
      ),
      child: Center(
        child: SizedBox(
          width: _docWidth,
          height: _docHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _DocumentGlyph(width: _docWidth, height: _docHeight),
              Positioned(
                top: (_docHeight - 3) * scanLinePosition,
                left: -6,
                right: -6,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.daisyBush.withValues(alpha: 0),
                        AppColors.daisyBush,
                        AppColors.lightPurple,
                        AppColors.daisyBush.withValues(alpha: 0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.daisyBush.withValues(alpha: 0.7),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small stylized "document with text lines" glyph, built from plain
/// boxes rather than an icon font asset so it doesn't depend on any icon
/// package matching the exact design.
class _DocumentGlyph extends StatelessWidget {
  const _DocumentGlyph({required this.width, required this.height});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 14, height: 14, decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(3),
          )),
          const SizedBox(height: 6),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: 28),
          const Spacer(),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: 34),
        ],
      ),
    );
  }

  Widget _line({required double width}) {
    return Container(
      width: width,
      height: 3,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
