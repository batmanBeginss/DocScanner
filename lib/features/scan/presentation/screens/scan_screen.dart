import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../export/presentation/providers/export_provider.dart';
import '../../../export/presentation/screens/name_file_screen.dart';
import '../../../export/presentation/widgets/export_format_sheet.dart';

enum _ScanState { requestingPermission, permissionDenied, ready, error }

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key,  required this.onCancel});

  final VoidCallback onCancel;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  _ScanState _state = _ScanState.requestingPermission;
  CameraController? _controller;
  FlashMode _flashMode = FlashMode.off;
  bool _isCapturing = false;

  late final AnimationController _scanLineController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    final status = await Permission.camera.request();

    if (!status.isGranted) {
      if (!mounted) return;
      setState(() => _state = _ScanState.permissionDenied);
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() => _state = _ScanState.error);
        return;
      }

      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();

      if (!mounted) return;
      setState(() {
        _controller = controller;
        _state = _ScanState.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _ScanState.error);
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    final next = _flashMode == FlashMode.off ? FlashMode.torch : FlashMode.off;
    await _controller!.setFlashMode(next);
    setState(() => _flashMode = next);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      final savedPath = await _persist(file.path, extension: 'jpg');
      await _startExportFlow([savedPath]);
    } catch (_) {
      _showErrorSnackBar('Could not capture the scan — try again.');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  /// Supports selecting one OR multiple images from the gallery.
  Future<void> _importPicture() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isEmpty) return;
    await _startExportFlow(picked.map((x) => x.path).toList());
  }


  Future<void> _startExportFlow(List<String> imagePaths) async {
    if (!mounted) return;
    final format = await showExportFormatSheet(context);
    if (format == null || !mounted) return; // user cancelled

    final exportProvider = ExportProvider(
      imagePaths: imagePaths,
      format: format,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: exportProvider,
          child: const NameFileScreen(),
        ),
      ),
    );
  }

  Future<String> _persist(String sourcePath, {required String extension}) async {
    final dir = await getApplicationDocumentsDirectory();
    final destination = '${dir.path}/tmp_${DateTime.now().millisecondsSinceEpoch}.$extension';
    await File(sourcePath).copy(destination);
    return destination;
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.black),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.black,
      child: SafeArea(
        child: switch (_state) {
          _ScanState.requestingPermission => const _CenteredMessage(
            icon: Icons.camera_alt_outlined,
            message: 'Requesting camera access…',
            showSpinner: true,
          ),
          _ScanState.permissionDenied => const _PermissionDeniedView(),
          _ScanState.error => const _CenteredMessage(
            icon: Icons.error_outline,
            message: 'Could not start the camera on this device.',
          ),
          _ScanState.ready => _CameraReadyView(
            controller: _controller!,
            flashMode: _flashMode,
            scanLineAnimation: _scanLineController,
            isCapturing: _isCapturing,
            onToggleFlash: _toggleFlash,
            onCapture: _capture,
            onImportPicture: _importPicture,
            onCancel: widget.onCancel,
          ),
        },
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  const _PermissionDeniedView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Camera access is off',
              style: AppTypography.title3.copyWith(color: AppColors.white),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'QuickScan needs camera access to scan documents. Enable it in Settings to continue.',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Open Settings', onPressed: () => openAppSettings()),
          ],
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.message, this.showSpinner = false});

  final IconData icon;
  final String message;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSpinner)
            const CircularProgressIndicator(color: AppColors.daisyBush)
          else
            Icon(icon, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraReadyView extends StatelessWidget {
  const _CameraReadyView({
    required this.controller,
    required this.flashMode,
    required this.scanLineAnimation,
    required this.isCapturing,
    required this.onToggleFlash,
    required this.onCapture,
    required this.onImportPicture,
    required this.onCancel,
  });

  final CameraController controller;
  final FlashMode flashMode;
  final Animation<double> scanLineAnimation;
  final bool isCapturing;
  final VoidCallback onToggleFlash;
  final VoidCallback onCapture;
  final VoidCallback onImportPicture;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 1,
            height: controller.value.previewSize?.width ?? 1,
            child: CameraPreview(controller),
          ),
        ),
        Container(color: Colors.black.withValues(alpha: 0.15)),
        Positioned(
          top: AppSpacing.md,
          left: AppSpacing.md,
          right: AppSpacing.md,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Align document in frame',
                  style: AppTypography.footnote.copyWith(color: AppColors.white),
                ),
              ),
              GestureDetector(
                onTap: onToggleFlash,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                  child: Icon(
                    flashMode == FlashMode.torch ? Icons.flash_on : Icons.flash_off,
                    color: AppColors.white,
                    size: AppSizes.iconMd,
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: SizedBox(
            width: 280,
            height: 380,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const _ViewfinderCorners(),
                AnimatedBuilder(
                  animation: scanLineAnimation,
                  builder: (context, child) {
                    return Positioned(
                      top: 8 + (380 - 16) * scanLineAnimation.value,
                      left: 12,
                      right: 12,
                      child: Container(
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
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: AppSpacing.lg,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _BottomAction(icon: Icons.image_outlined, label: 'Import', onTap: onImportPicture),
              _ShutterButton(isCapturing: isCapturing, onTap: onCapture),
              _BottomAction(icon: Icons.close, label: 'Cancel', onTap: onCancel),
            ],
          ),
        ),
      ],
    );
  }
}

class _ViewfinderCorners extends StatelessWidget {
  const _ViewfinderCorners();

  static const double _len = 32;
  static const double _thickness = 3;
  static const Color _color = AppColors.white;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(top: 0, left: 0, child: _corner(top: true, left: true)),
        Positioned(top: 0, right: 0, child: _corner(top: true, left: false)),
        Positioned(bottom: 0, left: 0, child: _corner(top: false, left: true)),
        Positioned(bottom: 0, right: 0, child: _corner(top: false, left: false)),
      ],
    );
  }

  Widget _corner({required bool top, required bool left}) {
    return Container(
      width: _len,
      height: _len,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          bottom: !top ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          left: left ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
          right: !left ? const BorderSide(color: _color, width: _thickness) : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(12) : Radius.zero,
          topRight: top && !left ? const Radius.circular(12) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(12) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(12) : Radius.zero,
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(icon, color: AppColors.white, size: AppSizes.iconMd),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption1.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.isCapturing, required this.onTap});

  final bool isCapturing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCapturing ? null : onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.daisyBush,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: isCapturing
            ? const Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
        )
            : const Icon(Icons.camera_alt, color: AppColors.white, size: 32),
      ),
    );
  }
}