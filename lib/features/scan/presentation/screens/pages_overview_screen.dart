import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_color_scheme.dart';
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
    final colors = context.colors;
    final session = context.watch<ScanSessionProvider>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        title: Text('${session.pageCount} Page${session.pageCount == 1 ? '' : 's'}', style: AppTypography.title3.copyWith(color: colors.textPrimary)),
      ),
      body: session.isEmpty
          ? Center(
        child: Text('No pages yet', style: AppTypography.body.copyWith(color: colors.textSecondary)),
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
                    side: BorderSide(color: colors.border),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('+ Add Page', style: AppTypography.buttonMedium.copyWith(color: colors.textPrimary)),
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
    final colors = context.colors;

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Icon(Icons.drag_handle, color: colors.textSecondary),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.file(File(page.displayPath), width: 56, height: 72, fit: BoxFit.cover),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text('Page ${index + 1}', style: AppTypography.headline.copyWith(color: colors.textPrimary)),
          ),
          IconButton(onPressed: onRetake, icon: Icon(Icons.camera_alt_outlined, color: colors.textSecondary), tooltip: 'Retake'),
          IconButton(onPressed: onRotate, icon: Icon(Icons.rotate_right, color: colors.textSecondary), tooltip: 'Rotate'),
          IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline, color: AppColors.pink), tooltip: 'Delete'),
        ],
      ),
    );
  }
}