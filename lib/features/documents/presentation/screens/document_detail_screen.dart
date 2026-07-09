import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/document.dart';
import '../../domain/usecases/delete_document.dart';
import '../../domain/usecases/rename_document.dart';
import '../providers/documents_change_notifier.dart';
import '../widgets/document_action_sheet.dart';
import '../widgets/rename_document_dialog.dart';

class DocumentDetailScreen extends StatefulWidget {
  const DocumentDetailScreen({super.key, required this.document});

  final Document document;

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  late Document _document = widget.document;
  late final PdfController _pdfController = PdfController(document: PdfDocument.openFile(_document.filePath));
  bool _isBusy = false;

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  Future<void> _openMenu() async {
    final action = await showDocumentActionSheet(context);
    if (action == null || !mounted) return;

    switch (action) {
      case DocumentAction.share:
        await _share();
      case DocumentAction.exportPdf:
        await _exportPdf();
      case DocumentAction.edit:
        await _edit();
      case DocumentAction.delete:
        await _delete();
    }
  }

  Future<void> _share() async {
    final file = File(_document.filePath);
    if (!await file.exists()) {
      _showSnackBar('File not found on disk.');
      return;
    }
    await Share.shareXFiles([XFile(_document.filePath)], text: _document.title);
  }

  Future<void> _exportPdf() async {
    final file = File(_document.filePath);
    if (!await file.exists()) {
      _showSnackBar('File not found on disk.');
      return;
    }
    await Share.shareXFiles([XFile(_document.filePath)], text: 'Export: ${_document.title}', subject: _document.title);
  }

  Future<void> _edit() async {
    final newTitle = await showRenameDocumentDialog(context, currentTitle: _document.title);
    if (newTitle == null || newTitle.isEmpty || !mounted) return;

    setState(() => _isBusy = true);
    final result = await sl<RenameDocument>().call(RenameDocumentParams(id: _document.id, newTitle: newTitle));
    if (!mounted) return;
    setState(() => _isBusy = false);

    result.fold(
          (_) => _showSnackBar('Could not rename the document.'),
          (_) {
        setState(() => _document = Document(
          id: _document.id,
          title: newTitle,
          filePath: _document.filePath,
          sizeBytes: _document.sizeBytes,
          pageCount: _document.pageCount,
          createdAt: _document.createdAt,
        ));
        sl<DocumentsChangeNotifier>().notifyDocumentsChanged();
      },
    );
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Delete Document?', style: AppTypography.title3.copyWith(color: context.colors.textPrimary)),
        content: Text(
          'This will permanently delete "${_document.title}". This can\'t be undone.',
          style: AppTypography.body.copyWith(color: context.colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel', style: AppTypography.body.copyWith(color: context.colors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete', style: AppTypography.body.copyWith(color: AppColors.pink, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final result = await sl<DeleteDocument>().call(_document);
    if (!mounted) return;

    result.fold(
          (_) {
        setState(() => _isBusy = false);
        _showSnackBar('Could not delete the document.');
      },
          (_) {
        sl<DocumentsChangeNotifier>().notifyDocumentsChanged();
        Navigator.of(context).pop();
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: context.colors.surface),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              title: _document.title,
              pageCount: _document.pageCount,
              onBack: () => Navigator.of(context).pop(),
              onMenu: _openMenu,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: PdfView(controller: _pdfController, scrollDirection: Axis.vertical),
                  ),
                ),
              ),
            ),
            if (_isBusy)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.lg),
                child: CircularProgressIndicator(color: AppColors.daisyBush),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.pageCount, required this.onBack, required this.onMenu});

  final String title;
  final int pageCount;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          _circleButton(context, icon: Icons.chevron_left, onTap: onBack),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title2.copyWith(color: context.colors.textPrimary, fontWeight: FontWeight.w700),
                ),
                Text(
                  '$pageCount page${pageCount == 1 ? '' : 's'}',
                  style: AppTypography.caption1.copyWith(color: context.colors.textSecondary),
                ),
              ],
            ),
          ),
          _circleButton(context, icon: Icons.more_horiz, onTap: onMenu),
        ],
      ),
    );
  }

  Widget _circleButton(BuildContext context, {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: context.colors.surfaceVariant, shape: BoxShape.circle),
        child: Icon(icon, color: context.colors.textPrimary),
      ),
    );
  }
}