import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../documents/data/datasources/file_storage_service.dart';
import '../../../documents/domain/usecases/add_document.dart';
import '../../../documents/presentation/providers/documents_change_notifier.dart';
import '../providers/scan_session_provider.dart';
import '../widgets/crop_corner_overlay.dart';

class SavePdfScreen extends StatefulWidget {
  const SavePdfScreen({super.key, required this.onSessionComplete});

  final VoidCallback onSessionComplete;

  @override
  State<SavePdfScreen> createState() => _SavePdfScreenState();
}

class _SavePdfScreenState extends State<SavePdfScreen> {
  final _controller = TextEditingController();
  bool _isSaving = false;

  Future<void> _save() async {
    final session = context.read<ScanSessionProvider>();
    if (session.isEmpty) return;

    setState(() => _isSaving = true);

    final name = _controller.text.trim().isEmpty
        ? 'Scan_${DateTime.now().millisecondsSinceEpoch}'
        : _controller.text.trim();

    final document = await sl<FileStorageService>().savePdf(
      sourcePaths: session.pages.map((p) => p.displayPath).toList(),
      baseName: name,
    );

    await sl<AddDocument>().call(document);
    sl<DocumentsChangeNotifier>().notifyDocumentsChanged();

    session.clear();

    if (!mounted) return;
    // Pop every pushed Crop/Filter/PagesOverview/Save screen off, back to
    // the shell (Scan tab), then switch to Home so the new PDF is visible.
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onSessionComplete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = context.watch<ScanSessionProvider>().pageCount;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(backgroundColor: AppColors.black, foregroundColor: AppColors.white, elevation: 0),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.white, size: 32),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Name File', style: AppTypography.title2.copyWith(color: AppColors.white)),
                const SizedBox(height: AppSpacing.xxs),
                Text('$pageCount page${pageCount == 1 ? '' : 's'}', style: AppTypography.footnote.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(AppRadius.md)),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: AppTypography.body.copyWith(color: AppColors.white),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter your name file',
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Save', isLoading: _isSaving, onPressed: _isSaving ? null : _save),
              ],
            ),
          ),
          if (_isSaving)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.daisyBush),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Generating PDF…', style: AppTypography.body.copyWith(color: AppColors.white)),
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