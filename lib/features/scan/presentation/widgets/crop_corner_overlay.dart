import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Draggable-corner crop overlay. [corners] are normalized 0..1 positions
/// (relative to the displayed image box) in order [topLeft, topRight,
/// bottomLeft, bottomRight]. Reports changes via [onCornersChanged].
class CropCornerOverlay extends StatefulWidget {
  const CropCornerOverlay({
    super.key,
    required this.corners,
    required this.onCornersChanged,
    required this.displaySize,
  });

  final List<Offset> corners;
  final ValueChanged<List<Offset>> onCornersChanged;
  final Size displaySize;

  @override
  State<CropCornerOverlay> createState() => _CropCornerOverlayState();
}

class _CropCornerOverlayState extends State<CropCornerOverlay> {
  static const double _handleRadius = 14;

  void _updateCorner(int index, Offset delta) {
    final updated = [...widget.corners];
    final current = updated[index];
    final newDx = (current.dx + delta.dx / widget.displaySize.width).clamp(0.0, 1.0);
    final newDy = (current.dy + delta.dy / widget.displaySize.height).clamp(0.0, 1.0);
    updated[index] = Offset(newDx, newDy);
    widget.onCornersChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.corners.map((c) => Offset(c.dx * widget.displaySize.width, c.dy * widget.displaySize.height)).toList();

    return SizedBox(
      width: widget.displaySize.width,
      height: widget.displaySize.height,
      child: Stack(
        children: [
          CustomPaint(
            size: widget.displaySize,
            painter: _QuadPainter(points),
          ),
          for (var i = 0; i < points.length; i++)
            Positioned(
              left: points[i].dx - _handleRadius,
              top: points[i].dy - _handleRadius,
              child: GestureDetector(
                onPanUpdate: (details) => _updateCorner(i, details.delta),
                child: Container(
                  width: _handleRadius * 2,
                  height: _handleRadius * 2,
                  decoration: BoxDecoration(
                    color: AppColors.daisyBush,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                    boxShadow: [
                      BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.6), blurRadius: 8, spreadRadius: 1),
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

/// Draws the quad outline + dims everything outside it, using
/// corner order [topLeft, topRight, bottomLeft, bottomRight].
class _QuadPainter extends CustomPainter {
  _QuadPainter(this.points);
  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final quadPath = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..lineTo(points[1].dx, points[1].dy)
      ..lineTo(points[3].dx, points[3].dy)
      ..lineTo(points[2].dx, points[2].dy)
      ..close();

    final overlayPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
      quadPath,
    );

    canvas.drawPath(overlayPath, Paint()..color = Colors.black.withValues(alpha: 0.55));
    canvas.drawPath(
      quadPath,
      Paint()
        ..color = AppColors.daisyBush
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _QuadPainter oldDelegate) => oldDelegate.points != points;
}