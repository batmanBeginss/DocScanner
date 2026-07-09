import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/scan_page.dart';
import '../providers/scan_session_provider.dart';
import 'capture_screen.dart';
import 'multi_page_crop_screen.dart';
import 'save_pdf_screen.dart';

class PagesOverviewScreen extends StatefulWidget {
  const PagesOverviewScreen({super.key, required this.onSessionComplete});

  final VoidCallback onSessionComplete;

  /// Used by FilterScreen's popUntil to return here after an "+ Add Page"
  /// or "Retake" batch finishes, instead of pushing a duplicate instance.
  static const String routeName = 'scan/pages_overview';

  @override
  State<PagesOverviewScreen> createState() => _PagesOverviewScreenState();
}

class _PagesOverviewScreenState extends State<PagesOverviewScreen> {
  Future<void> _addAnotherPage() async {
    final session = context.read<ScanSessionProvider>();

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: session,
          child: CaptureScreen(
            existingSession: session,
            isAddPageMode: true,
            onCancel: () => Navigator.of(context).pop(),
            onSessionComplete: widget.onSessionComplete,
          ),
        ),
      ),
    );
  }

  Future<void> _retakePage(String id) async {
    final session = context.read<ScanSessionProvider>();

    final captured = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: session,
          child: CaptureScreen(
            existingSession: session,
            retakePageId: id,
            isAddPageMode: true,
            onCancel: () => Navigator.of(context).pop(),
            onSessionComplete: widget.onSessionComplete,
          ),
        ),
      ),
    );

    if (captured != true || !mounted) return;

    // Let the user re-crop the freshly retaken photo, same as any other
    // page — MultiPageCropScreen handles a single-item batch fine.
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: session,
          child: MultiPageCropScreen(
            pageIds: [id],
            isAddPageMode: true,
            onSessionComplete: widget.onSessionComplete,
          ),
        ),
      ),
    );
  }

  void _rotatePage(String id) {
    context.read<ScanSessionProvider>().rotatePage(id, clockwise: true);
  }

  void _removePage(String id) {
    context.read<ScanSessionProvider>().removePage(id);
  }

  void _proceedToSave() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<ScanSessionProvider>(),
          child: SavePdfScreen(onSessionComplete: widget.onSessionComplete),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<ScanSessionProvider>();

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: Text('${session.pageCount} Page${session.pageCount == 1 ? '' : 's'}', style: AppTypography.title3.copyWith(color: AppColors.white)),
      ),
      body: session.isEmpty
          ? Center(
        child: Text('No pages yet', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
      )
          : ReorderableListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: session.pageCount,
        onReorder: (oldIndex, newIndex) => session.reorder(oldIndex, newIndex),
        itemBuilder: (context, index) {
          final page = session.pages[index];
          return _PageCard(
            key: ValueKey(page.id),
            page: page,
            index: index,
            onRetake: () => _retakePage(page.id),
            onRotate: () => _rotatePage(page.id),
            onRemove: () => _removePage(page.id),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _addAnotherPage,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('+ Add Page', style: AppTypography.buttonMedium.copyWith(color: AppColors.white)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: session.isEmpty ? null : _proceedToSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.daisyBush,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('Save as PDF', style: AppTypography.buttonMedium.copyWith(color: AppColors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageCard extends StatelessWidget {
  const _PageCard({
    super.key,
    required this.page,
    required this.index,
    required this.onRetake,
    required this.onRotate,
    required this.onRemove,
  });

  final ScanPage page;
  final int index;
  final VoidCallback onRetake;
  final VoidCallback onRotate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.only(right: AppSpacing.xs),
              child: Icon(Icons.drag_handle, color: AppColors.textSecondary),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.file(File(page.displayPath), width: 56, height: 72, fit: BoxFit.cover),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text('Page ${index + 1}', style: AppTypography.headline.copyWith(color: AppColors.white)),
          ),
          IconButton(onPressed: onRetake, icon: const Icon(Icons.camera_alt_outlined, color: AppColors.textSecondary), tooltip: 'Retake'),
          IconButton(onPressed: onRotate, icon: const Icon(Icons.rotate_right, color: AppColors.textSecondary), tooltip: 'Rotate'),
          IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline, color: AppColors.pink), tooltip: 'Delete'),
        ],
      ),
    );
  }
}