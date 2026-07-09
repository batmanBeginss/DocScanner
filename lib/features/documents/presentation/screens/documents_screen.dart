/*
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../home/presentation/widgets/document_tile.dart';
import '../../domain/entities/document.dart';
import '../../domain/usecases/get_recent_document.dart';
import '../providers/documents_change_notifier.dart';
import 'document_detail_screen.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  late Future<List<Document>> _documentsFuture;
  int _lastSeenVersion = -1;

  @override
  void initState() {
    super.initState();
    _documentsFuture = _loadDocuments();
  }

  Future<List<Document>> _loadDocuments() async {
    final result = await sl<GetRecentDocuments>().call(const GetRecentDocumentsParams(limit: 100));
    return result.fold((_) => <Document>[], (docs) => docs);
  }

  Future<void> _refresh() async {
    setState(() => _documentsFuture = _loadDocuments());
    await _documentsFuture;
  }

  void _openDocumentDetail(Document document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DocumentDetailScreen(document: document)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final version = context.watch<DocumentsChangeNotifier>().version;
    if (_lastSeenVersion == -1) {
      _lastSeenVersion = version;
    } else if (version != _lastSeenVersion) {
      _lastSeenVersion = version;
      _documentsFuture = _loadDocuments();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Documents', style: AppTypography.title1.copyWith(color: AppColors.white)),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                color: AppColors.daisyBush,
                backgroundColor: AppColors.black,
                child: FutureBuilder<List<Document>>(
                  future: _documentsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.daisyBush));
                    }

                    final documents = snapshot.data ?? const [];
                    if (documents.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: AppSpacing.xxl),
                          Center(
                            child: Text(
                              'No documents yet',
                              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      itemCount: documents.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        return DocumentTile(document: documents[index], onTap: () => _openDocumentDetail(documents[index]));
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/
