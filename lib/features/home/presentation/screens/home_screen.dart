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
import '../widgets/document_sort_bar.dart';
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
    final colors = context.colors;

    final version = context.watch<DocumentsChangeNotifier>().version;
    if (_lastSeenVersion == -1) {
      _lastSeenVersion = version;
    } else if (version != _lastSeenVersion) {
      _lastSeenVersion = version;
      _documentsFuture = _loadDocuments();
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refresh,
        color: AppColors.daisyBush,
        backgroundColor: colors.surface,
        child: FutureBuilder<List<Document>>(
          future: _documentsFuture,
          builder: (context, snapshot) {
            final isLoading = snapshot.connectionState != ConnectionState.done;
            final documents = _applyFilterAndSort(snapshot.data ?? const []);

            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xxl),
              children: [
                Text('My Documents', style: AppTypography.title1.copyWith(color: colors.textPrimary)),
                const SizedBox(height: AppSpacing.md),
                DocumentSearchSortBar(
                  searchController: _searchController,
                  sortOption: _sortOption,
                  onSortChanged: (option) => setState(() => _sortOption = option),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sorted by ${_sortOption.label}',
                  style: AppTypography.caption1.copyWith(color: colors.textSecondary),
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
                        _query.isEmpty ? 'No documents yet — tap Scan below to add one.' : 'No documents match "$_query".',
                        style: AppTypography.body.copyWith(color: colors.textSecondary),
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
    );
  }
}