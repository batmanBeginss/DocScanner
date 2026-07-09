import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../documents/domain/entities/document.dart';
import '../../../documents/domain/usecases/get_all_documents.dart';
import '../../../documents/presentation/providers/documents_change_notifier.dart';
import '../../../documents/presentation/screens/document_detail_screen.dart';
import '../../../documents/presentation/widgets/document_sort_bar.dart';
import '../widgets/document_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  late Future<List<Document>> _documentsFuture;
  int _lastSeenVersion = -1;

  final _searchController = TextEditingController();
  String _query = '';
  DocumentSortOption _sortOption = DocumentSortOption.date;

  @override
  void initState() {
    super.initState();
    _documentsFuture = _loadDocuments();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  Future<List<Document>> _loadDocuments() async {
    final result = await sl<GetAllDocuments>().call(const NoParams());
    return result.fold((_) => <Document>[], (docs) => docs);
  }

  Future<void> refresh() async {
    setState(() => _documentsFuture = _loadDocuments());
    await _documentsFuture;
  }

  List<Document> _applyFilterAndSort(List<Document> documents) {
    final filtered = _query.isEmpty
        ? documents
        : documents.where((d) => d.title.toLowerCase().contains(_query)).toList();

    final sorted = [...filtered];
    switch (_sortOption) {
      case DocumentSortOption.date:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case DocumentSortOption.name:
        sorted.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case DocumentSortOption.size:
        sorted.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    }
    return sorted;
  }

  void _openScan() => widget.onNavigateToTab(1);

  void _openDocumentDetail(Document document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DocumentDetailScreen(document: document)),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      child: Stack(
        children: [
          RefreshIndicator(
            onRefresh: refresh,
            color: AppColors.daisyBush,
            backgroundColor: context.colors.surface,
            child: FutureBuilder<List<Document>>(
              future: _documentsFuture,
              builder: (context, snapshot) {
                final isLoading = snapshot.connectionState != ConnectionState.done;
                final documents = _applyFilterAndSort(snapshot.data ?? const []);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
                  children: [
                    Text('My Documents', style: AppTypography.title1.copyWith(color: context.colors.textPrimary)),
                    const SizedBox(height: AppSpacing.md),
                    DocumentSearchSortBar(
                      searchController: _searchController,
                      sortOption: _sortOption,
                      onSortChanged: (option) => setState(() => _sortOption = option),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Center(child: CircularProgressIndicator(color: AppColors.daisyBush)),
                      )
                    else if (documents.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                        child: Center(
                          child: Text(
                            _query.isEmpty ? 'No documents yet — tap + to scan one.' : 'No documents match "$_query".',
                            style: AppTypography.body.copyWith(color: context.colors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      ...documents.map(
                            (doc) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: DocumentTile(document: doc, onTap: () => _openDocumentDetail(doc)),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            right: AppSpacing.md,
            bottom: AppSpacing.lg,
            child: _ScanFab(onTap: _openScan),
          ),
        ],
      ),
    );
  }
}

class _ScanFab extends StatelessWidget {
  const _ScanFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.daisyBush,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppColors.daisyBush.withValues(alpha: 0.45), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: const Icon(Icons.add, color: AppColors.white, size: 28),
      ),
    );
  }
}