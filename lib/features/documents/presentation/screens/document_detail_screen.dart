import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/document.dart';
import '../../domain/usecases/delete_document.dart';
import '../../domain/usecases/rename_document.dart';
import '../providers/documents_change_notifier.dart';
import '../widgets/document_action_sheet.dart';
import '../widgets/rename_document_dialog.dart';
import 'package:pdfx/pdfx.dart';

class DocumentDetailScreen extends StatefulWidget {
  const DocumentDetailScreen({super.key, required this.document});

  final Document document;

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  late Document _document = widget.document;
  bool _isBusy = false;

  Future<void> _openMenu() async {
    final action = await showDocumentActionSheet(context);
    if (action == null || !mounted) return;

    switch (action) {
      case DocumentAction.share:
        await _share();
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
          type: _document.type,
          filePath: _document.filePath,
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
        backgroundColor: AppColors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Delete Document?', style: AppTypography.title3.copyWith(color: AppColors.white)),
        content: Text(
          'This will permanently delete "${_document.title}". This can\'t be undone.',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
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
      SnackBar(content: Text(message), backgroundColor: AppColors.black),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(title: _document.title, onBack: () => Navigator.of(context).pop(), onMenu: _openMenu),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _DocumentPreview(document: _document),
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
  const _TopBar({required this.title, required this.onBack, required this.onMenu});

  final String title;
  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          _circleButton(icon: Icons.chevron_left, onTap: onBack),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title2.copyWith(color: AppColors.white, fontWeight: FontWeight.w700),
            ),
          ),
          _circleButton(icon: Icons.more_horiz, onTap: onMenu),
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.white),
      ),
    );
  }
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.document});

  final Document document;

  @override
  Widget build(BuildContext context) {
    switch (document.type) {
      case DocumentType.image:
        return _ImagePreview(path: document.filePath);
      case DocumentType.doc:
        return _TextPreview(path: document.filePath);
      case DocumentType.pdf:
        return _PdfPreview(path: document.filePath);
    }
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Image.file(File(path), fit: BoxFit.contain),
      ),
    );
  }
}

class _TextPreview extends StatelessWidget {
  const _TextPreview({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: File(path).readAsString(),
      builder: (context, snapshot) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 12))],
          ),
          child: SingleChildScrollView(
            child: Text(
              snapshot.data ?? 'Loading…',
              style: AppTypography.body.copyWith(color: AppColors.textPrimary),
            ),
          ),
        );
      },
    );
  }
}

class _PdfPreview extends StatefulWidget {
  const _PdfPreview({required this.path});
  final String path;

  @override
  State<_PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<_PdfPreview> {
  late final PdfController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfController(
      document: PdfDocument.openFile(widget.path),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.65,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: PdfView(
          controller: _controller,
          scrollDirection: Axis.vertical,
        ),
      ),
    );
  }
}