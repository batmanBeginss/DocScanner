import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/route_observer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/image_processing_service.dart';
import '../providers/scan_session_provider.dart';
import '../widgets/camera_ui_widgets.dart';
import 'multi_page_crop_screen.dart';

enum _ScanState { requestingPermission, permissionDenied, ready, error, paused }

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    this.existingSession,
    this.retakePageId,
    this.isAddPageMode = false,
    required this.onCancel,
    required this.onSessionComplete,
  });

  final ScanSessionProvider? existingSession;
  final String? retakePageId;
  final bool isAddPageMode;
  final VoidCallback onCancel;
  final VoidCallback onSessionComplete;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> with SingleTickerProviderStateMixin, RouteAware {
  _ScanState _state = _ScanState.requestingPermission;
  CameraController? _controller;
  FlashMode _flashMode = FlashMode.off;
  bool _isCapturing = false;

  late final ScanSessionProvider _session =
      widget.existingSession ?? ScanSessionProvider(sl<ImageProcessingService>());

  final List<String> _pendingPageIds = [];

  bool get _isRetakeMode => widget.retakePageId != null;

  late final AnimationController _scanLineController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _setup();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() => _pauseCamera();

  @override
  void didPopNext() => _resumeCamera();

  Future<void> _pauseCamera() async {
    final controller = _controller;
    if (controller == null) return;
    _controller = null;
    setState(() => _state = _ScanState.paused);
    await controller.dispose();
  }

  Future<void> _resumeCamera() async {
    if (_state != _ScanState.paused) return;
    setState(() => _state = _ScanState.requestingPermission);
    await _setup();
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

      final controller = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: false);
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

  Future<String> _persist(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final destination = '${dir.path}/tmp_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await File(sourcePath).copy(destination);
    return destination;
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      final savedPath = await _persist(file.path);

      if (_isRetakeMode) {
        // Retake just replaces the raw image and hands control back to
        // whichever crop screen pushed this — it will detect the change
        // and reload. This is the fix: no more separate CropScreen push
        // (and previously, before that, no more OS camera at all).
        await _session.retakePage(widget.retakePageId!, savedPath);
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        final page = _session.addPage(savedPath);
        setState(() => _pendingPageIds.add(page.id));
      }
    } catch (_) {
      _showErrorSnackBar('Could not capture the scan — try again.');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _importPictures() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isEmpty) return;

    for (final file in picked) {
      final savedPath = await _persist(file.path);
      final page = _session.addPage(savedPath);
      _pendingPageIds.add(page.id);
    }
    setState(() {});
  }

  void _removePending(String id) {
    _session.removePage(id);
    setState(() => _pendingPageIds.remove(id));
  }

  Future<void> _continue() async {
    if (_pendingPageIds.isEmpty) return;

    final queue = List<String>.from(_pendingPageIds);
    setState(() => _pendingPageIds.clear());

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: _session,
          child: MultiPageCropScreen(
            pageIds: queue,
            isAddPageMode: widget.isAddPageMode,
            onSessionComplete: widget.onSessionComplete,
          ),
        ),
      ),
    );
  }

  void _cancel() {
    for (final id in _pendingPageIds) {
      _session.removePage(id);
    }
    _pendingPageIds.clear();
    widget.onCancel();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.black),
    );
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _controller?.dispose();
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Material (not a bare Container) — this screen gets pushed as its
    // own route for Add Page/Retake, with no Scaffold above it in that
    // case, so it needs to provide its own Material ancestor. Without
    // this, Text widgets fall back to Flutter's "missing Material" debug
    // style — yellow, underlined — which is exactly the bug reported on
    // the Retake screen.
    return Material(
      color: AppColors.black,
      child: SafeArea(
        child: switch (_state) {
          _ScanState.requestingPermission || _ScanState.paused => const CameraCenteredMessage(
            icon: Icons.camera_alt_outlined,
            message: 'Starting camera…',
            showSpinner: true,
          ),
          _ScanState.permissionDenied => CameraPermissionDeniedView(onOpenSettings: () => openAppSettings()),
          _ScanState.error => const CameraCenteredMessage(
            icon: Icons.error_outline,
            message: 'Could not start the camera on this device.',
          ),
          _ScanState.ready => _CameraReadyView(
            controller: _controller!,
            flashMode: _flashMode,
            scanLineAnimation: _scanLineController,
            isCapturing: _isCapturing,
            isRetakeMode: _isRetakeMode,
            pendingPageIds: _pendingPageIds,
            session: _session,
            onToggleFlash: _toggleFlash,
            onCapture: _capture,
            onImportPictures: _importPictures,
            onRemovePending: _removePending,
            onContinue: _continue,
            onCancel: _cancel,
          ),
        },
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
    required this.isRetakeMode,
    required this.pendingPageIds,
    required this.session,
    required this.onToggleFlash,
    required this.onCapture,
    required this.onImportPictures,
    required this.onRemovePending,
    required this.onContinue,
    required this.onCancel,
  });

  final CameraController controller;
  final FlashMode flashMode;
  final Animation<double> scanLineAnimation;
  final bool isCapturing;
  final bool isRetakeMode;
  final List<String> pendingPageIds;
  final ScanSessionProvider session;
  final VoidCallback onToggleFlash;
  final VoidCallback onCapture;
  final VoidCallback onImportPictures;
  final ValueChanged<String> onRemovePending;
  final VoidCallback onContinue;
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
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  isRetakeMode
                      ? 'Retake this page'
                      : pendingPageIds.isEmpty
                      ? 'Align document in frame'
                      : '${pendingPageIds.length} page${pendingPageIds.length == 1 ? '' : 's'} captured',
                  style: AppTypography.footnote.copyWith(color: AppColors.white),
                ),
              ),
              GestureDetector(
                onTap: onToggleFlash,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                  child: Icon(flashMode == FlashMode.torch ? Icons.flash_on : Icons.flash_off, color: AppColors.white, size: AppSizes.iconMd),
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
                const ViewfinderCorners(),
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
                          gradient: const LinearGradient(colors: [AppColors.daisyBush, AppColors.lightPurple]),
                          boxShadow: [BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.8), blurRadius: 16, spreadRadius: 2)],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        // Bottom section: shutter row FIRST, then the captured/selected
        // thumbnail strip and Continue button BELOW it — this ordering is
        // the fix for "show captured pictures below the capture button".
        Positioned(
          left: 0,
          right: 0,
          bottom: AppSpacing.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!isRetakeMode)
                    CameraBottomAction(icon: Icons.image_outlined, label: 'Import', onTap: onImportPictures)
                  else
                    const SizedBox(width: 48),
                  ShutterButton(isCapturing: isCapturing, onTap: onCapture),
                  _CancelAction(onTap: onCancel),
                ],
              ),
              if (!isRetakeMode && pendingPageIds.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: pendingPageIds.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final id = pendingPageIds[index];
                      final page = session.pageById(id);
                      if (page == null) return const SizedBox.shrink();
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Image.file(File(page.displayPath), width: 56, height: 64, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: GestureDetector(
                              onTap: () => onRemovePending(id),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(color: AppColors.pink, shape: BoxShape.circle),
                                child: const Icon(Icons.close, size: 12, color: AppColors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.daisyBush,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      icon: const Icon(Icons.check, color: AppColors.white),
                      label: Text(
                        'Continue • ${pendingPageIds.length} page${pendingPageIds.length == 1 ? '' : 's'}',
                        style: AppTypography.buttonMedium.copyWith(color: AppColors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CancelAction extends StatelessWidget {
  const _CancelAction({required this.onTap});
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
            child: const Icon(Icons.close, color: AppColors.white, size: AppSizes.iconMd),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text('Cancel', style: AppTypography.caption1.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }
}

class CameraBottomAction extends StatelessWidget {
  const CameraBottomAction({super.key, required this.icon, required this.label, required this.onTap});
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