import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../documents/data/datasources/file_storage_service.dart';
import '../../../documents/domain/entities/document.dart';
import '../../../documents/domain/usecases/add_document.dart';
import '../../../documents/presentation/providers/documents_change_notifier.dart';
import '../providers/scan_session_provider.dart';
import 'export_success_screen.dart';

class SavePdfScreen extends StatefulWidget {
  const SavePdfScreen({super.key, required this.onSessionComplete});

  final VoidCallback onSessionComplete;

  @override
  State<SavePdfScreen> createState() => _SavePdfScreenState();
}

class _SavePdfScreenState extends State<SavePdfScreen> {
  final _controller = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  Future<void> _save() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      setState(() => _errorText = 'File name can\'t be empty');
      return;
    }

    final session = context.read<ScanSessionProvider>();
    if (session.isEmpty) return;

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final Document document = await sl<FileStorageService>().savePdf(
      sourcePaths: session.pages.map((p) => p.displayPath).toList(),
      baseName: name,
    );

    await sl<AddDocument>().call(document);
    sl<DocumentsChangeNotifier>().notifyDocumentsChanged();

    session.clear();

    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExportSuccessScreen(
          fileName: document.title,
          filePath: document.filePath,
          onSessionComplete: widget.onSessionComplete,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pageCount = context.watch<ScanSessionProvider>().pageCount;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(backgroundColor: colors.background, foregroundColor: colors.textPrimary, elevation: 0),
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
                  decoration: BoxDecoration(
                    color: AppColors.lightPurple.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Center(
                    child: AppIcon(AppIcons.pdf, size: 32, color: AppColors.lightPurple),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Name File', style: AppTypography.title2.copyWith(color: colors.textPrimary)),
                const SizedBox(height: AppSpacing.xxs),
                Text('$pageCount page${pageCount == 1 ? '' : 's'}', style: AppTypography.footnote.copyWith(color: colors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: _errorText != null ? Border.all(color: AppColors.error, width: 1.5) : null,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: AppTypography.body.copyWith(color: colors.textPrimary),
                    cursorColor: AppColors.daisyBush,
                    onChanged: (_) {
                      if (_errorText != null) setState(() => _errorText = null);
                    },
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter your file name',
                      hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_errorText!, style: AppTypography.caption1.copyWith(color: AppColors.error)),
                  ),
                ],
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