import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// The document-stack illustration with a looping scan line, plus the
/// "Done Scan {count}" pill underneath it. Tapping the pill (or the
/// illustration) starts a new scan.
class HomeScanIllustration extends StatefulWidget {
  const HomeScanIllustration({
    super.key,
    required this.scanCount,
    required this.onTap,
  });

  final int scanCount;
  final VoidCallback onTap;

  @override
  State<HomeScanIllustration> createState() => _HomeScanIllustrationState();
}

class _HomeScanIllustrationState extends State<HomeScanIllustration> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  late final Animation<double> _scanLine = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        children: [
          SizedBox(
            width: 220,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Faint stacked cards behind, for depth.
                Transform.rotate(
                  angle: -0.12,
                  child: _cardShape(width: 170, height: 220, opacity: 0.15),
                ),
                Transform.rotate(
                  angle: 0.08,
                  child: _cardShape(width: 170, height: 220, opacity: 0.25),
                ),
                // Main document card with the text-line glyph.
                _DocumentCard(),
                // Animated scan beam.
                AnimatedBuilder(
                  animation: _scanLine,
                  builder: (context, child) {
                    return Positioned(
                      top: 20 + (220 - 40) * _scanLine.value,
                      child: Container(
                        width: 190,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(
                            colors: [AppColors.daisyBush, AppColors.lightPurple],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.daisyBush.withValues(alpha: 0.8),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.daisyBush,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              'Done Scan ${widget.scanCount}',
              style: AppTypography.buttonMedium.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardShape({required double width, required double height, required double opacity}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 230,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
          ),
          const SizedBox(height: AppSpacing.sm),
          _line(width: double.infinity),
          const SizedBox(height: 6),
          _line(width: double.infinity),
          const SizedBox(height: 6),
          _line(width: 90),
          const Spacer(),
          _line(width: double.infinity),
          const SizedBox(height: 6),
          _line(width: double.infinity),
          const SizedBox(height: 6),
          _line(width: 110),
        ],
      ),
    );
  }

  Widget _line({required double width}) {
    return Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)),
    );
  }
}