import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// A from-scratch "document being scanned" animation — no image/SVG
/// assets involved. Draws a simple document card (header block + text
/// lines) using plain Containers, with a glowing brand-color line
/// sweeping down across it on a loop.
///
/// The tile background is intentionally FIXED dark, not theme-reactive —
/// same reasoning as the camera screen: this keeps the white document
/// card and glowing scan line legible regardless of whether the app is
/// in light or dark mode, rather than washing out against a white page
/// background.
class ScanningDocumentAnimation extends StatelessWidget {
  const ScanningDocumentAnimation({
    super.key,
    required this.scanLineValue,
    this.tileSize = 160,
  });

  /// 0.0 (top of the document) .. 1.0 (bottom) — feed it a repeating
  /// AnimationController value from the parent screen.
  final double scanLineValue;
  final double tileSize;

  static const Color _tileBackground = Color(0xFF15151F);
  static const Color _tileBorder = Color(0x1FFFFFFF); // white @ 12%

  double get _cardWidth => tileSize * 0.56;
  double get _cardHeight => tileSize * 0.72;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tileSize,
      height: tileSize,
      decoration: BoxDecoration(
        color: _tileBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: _tileBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: _cardWidth,
          height: _cardHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _DocumentCard(width: _cardWidth, height: _cardHeight),
              Positioned(
                top: (_cardHeight - 3) * scanLineValue,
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
                      BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.7), blurRadius: 8, spreadRadius: 1),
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

/// A simple document card built from plain boxes — a small header block
/// plus a handful of "text line" bars, no image assets involved.
class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.width, required this.height});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final linePad = width * 0.12;

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(linePad),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width * 0.22,
            height: width * 0.22,
            decoration: BoxDecoration(
              color: const Color(0xFFE3E3E8),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 6),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: width * 0.4),
          const Spacer(),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: double.infinity),
          const SizedBox(height: 4),
          _line(width: width * 0.5),
        ],
      ),
    );
  }

  Widget _line({required double width}) {
    return Container(
      width: width,
      height: 3,
      decoration: BoxDecoration(
        color: const Color(0xFFC6C6C8),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}