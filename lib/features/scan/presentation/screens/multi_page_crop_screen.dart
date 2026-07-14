import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/scan_session_provider.dart';
import '../widgets/crop_corner_overlay.dart';
import '../widgets/page_indicator_badge.dart';
import 'capture_screen.dart';
import 'multi_page_filter_screen.dart';

class MultiPageCropScreen extends StatefulWidget {
  const MultiPageCropScreen({
    super.key,
    required this.pageIds,
    required this.isAddPageMode,
    required this.onSessionComplete,
  });

  final List<String> pageIds;
  final bool isAddPageMode;
  final VoidCallback onSessionComplete;

  @override
  State<MultiPageCropScreen> createState() => _MultiPageCropScreenState();
}

class _MultiPageCropScreenState extends State<MultiPageCropScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  final Map<String, List<Offset>> _cornersByPageId = {};
  bool _isProcessing = false;

  List<Offset> _cornersFor(String pageId) {
    return _cornersByPageId.putIfAbsent(
      pageId,
          () => const [
        Offset(0.08, 0.08),
        Offset(0.92, 0.08),
        Offset(0.08, 0.92),
        Offset(0.92, 0.92),
      ],
    );
  }

  Future<void> _rotate({required bool clockwise}) async {
    final session = context.read<ScanSessionProvider>();
    final pageId = widget.pageIds[_currentIndex];

    setState(() => _isProcessing = true);
    try {
      await session.rotatePage(pageId, clockwise: clockwise);
      _cornersByPageId.remove(pageId);
    } catch (_) {
      _showError('Could not rotate the image — try again.');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _retake() async {
    final session = context.read<ScanSessionProvider>();
    final pageId = widget.pageIds[_currentIndex];

    final captured = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: session,
          child: CaptureScreen(
            existingSession: session,
            retakePageId: pageId,
            isAddPageMode: true,
            onCancel: () => Navigator.of(context).pop(),
            onSessionComplete: widget.onSessionComplete,
          ),
        ),
      ),
    );

    if (captured == true) {
      _cornersByPageId.remove(pageId);
      setState(() {});
    }
  }

  Future<Size> _decodeSize(String path) async {
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return Size(frame.image.width.toDouble(), frame.image.height.toDouble());
  }

  Future<void> _confirmAndAdvance() async {
    final session = context.read<ScanSessionProvider>();
    final pageId = widget.pageIds[_currentIndex];
    final page = session.pageById(pageId);
    if (page == null) return;

    setState(() => _isProcessing = true);
    try {
      final imageSize = await _decodeSize(page.rawImagePath);
      final corners = _cornersFor(pageId);
      final scaled = corners.map((c) => Offset(c.dx * imageSize.width, c.dy * imageSize.height)).toList();

      await session.cropPage(
        id: pageId,
        topLeft: scaled[0],
        topRight: scaled[1],
        bottomLeft: scaled[2],
        bottomRight: scaled[3],
      );

      if (!mounted) return;

      if (_currentIndex < widget.pageIds.length - 1) {
        await _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        setState(() => _isProcessing = false);
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: session,
              child: MultiPageFilterScreen(
                pageIds: widget.pageIds,
                isAddPageMode: widget.isAddPageMode,
                onSessionComplete: widget.onSessionComplete,
              ),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isProcessing = false);
      _showError('Could not crop this image — try adjusting the corners again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLast = _currentIndex == widget.pageIds.length - 1;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        title: Text('Adjust Edges', style: AppTypography.title3.copyWith(color: colors.textPrimary)),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.pageIds.length,
                  onPageChanged: (index) => setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final session = context.watch<ScanSessionProvider>();
                    final pageId = widget.pageIds[index];
                    final page = session.pageById(pageId);
                    if (page == null) return const SizedBox.shrink();

                    return _CropPageEditor(
                      key: ValueKey('${page.id}_${page.rawImagePath}'),
                      imagePath: page.rawImagePath,
                      corners: _cornersFor(pageId),
                      onCornersChanged: (updated) => setState(() => _cornersByPageId[pageId] = updated),
                    );
                  },
                ),
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: PageIndicatorBadge(current: _currentIndex + 1, total: widget.pageIds.length),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(icon: Icons.rotate_left, label: 'Rotate Left', onTap: _isProcessing ? null : () => _rotate(clockwise: false)),
                _ActionButton(icon: Icons.camera_alt_outlined, label: 'Retake', onTap: _isProcessing ? null : _retake),
                _ActionButton(icon: Icons.rotate_right, label: 'Rotate Right', onTap: _isProcessing ? null : () => _rotate(clockwise: true)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isProcessing ? null : _confirmAndAdvance,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.daisyBush,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
                child: _isProcessing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                    : Text(
                  isLast ? 'Confirm & Continue to Filters' : 'Confirm & Next Page',
                  style: AppTypography.buttonLarge.copyWith(color: AppColors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CropPageEditor extends StatefulWidget {
  const _CropPageEditor({super.key, required this.imagePath, required this.corners, required this.onCornersChanged});

  final String imagePath;
  final List<Offset> corners;
  final ValueChanged<List<Offset>> onCornersChanged;

  @override
  State<_CropPageEditor> createState() => _CropPageEditorState();
}

class _CropPageEditorState extends State<_CropPageEditor> {
  ui.Image? _decodedImage;
  Size? _imageSize;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = File(widget.imagePath);
      if (!await file.exists()) {
        if (mounted) setState(() => _error = 'Image missing — try retaking this page.');
        return;
      }
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _decodedImage = frame.image;
        _imageSize = Size(frame.image.width.toDouble(), frame.image.height.toDouble());
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load this image.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(_error!, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: colors.textSecondary)),
        ),
      );
    }
    if (_decodedImage == null || _imageSize == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.daisyBush));
    }

    // The crop workspace itself stays on a dark backdrop even in light
    // mode — this is the same convention as the camera view: dragging
    // corners against a busy light background makes the handles and dim
    // overlay much harder to see, and every scanner app (including
    // Google Drive's, CamScanner, etc.) keeps this specific step dark
    // regardless of app theme.
    return Container(
      color: Colors.black,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageAspect = _imageSize!.width / _imageSize!.height;
            var displayWidth = constraints.maxWidth;
            var displayHeight = displayWidth / imageAspect;
            if (displayHeight > constraints.maxHeight) {
              displayHeight = constraints.maxHeight;
              displayWidth = displayHeight * imageAspect;
            }
            final displaySize = Size(displayWidth, displayHeight);

            return SizedBox(
              width: displaySize.width,
              height: displaySize.height,
              child: Stack(
                children: [
                  RawImage(image: _decodedImage, width: displaySize.width, height: displaySize.height, fit: BoxFit.fill),
                  CropCornerOverlay(
                    corners: widget.corners,
                    displaySize: displaySize,
                    onCornersChanged: widget.onCornersChanged,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: colors.surfaceVariant, shape: BoxShape.circle),
            child: Icon(icon, color: onTap == null ? colors.textDisabled : colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption1.copyWith(color: colors.textSecondary)),
        ],
      ),
    );
  }
}