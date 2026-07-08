import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../documents/domain/entities/document.dart';
import '../../../documents/domain/usecases/get_recent_document.dart';
import '../../../documents/domain/usecases/get_total_scan_count.dart';
import '../../../documents/presentation/providers/documents_change_notifier.dart';
import '../../../documents/presentation/screens/document_detail_screen.dart';
import '../widgets/document_tile.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_text.dart';
import '../widgets/home_scan_illustration.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _homeDataFuture;
  int _lastSeenVersion = -1;

  @override
  void initState() {
    super.initState();
    _homeDataFuture = _loadHomeData();
  }

  Future<_HomeData> _loadHomeData() async {
    final recentResult = await sl<GetRecentDocuments>().call(const GetRecentDocumentsParams(limit: 5));
    final countResult = await sl<GetTotalScanCount>().call(const NoParams());

    final documents = recentResult.fold((_) => <Document>[], (docs) => docs);
    final count = countResult.fold((_) => 0, (c) => c);

    return _HomeData(documents: documents, scanCount: count);
  }

  Future<void> refresh() async {
    setState(() => _homeDataFuture = _loadHomeData());
    await _homeDataFuture;
  }

  void _openScanTab() => widget.onNavigateToTab(1);

  void _openDocumentDetail(Document document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DocumentDetailScreen(document: document)),
    );
  }

  void _openSettings() {
    // TODO: build the settings screen; no-op for now.
  }

  @override
  Widget build(BuildContext context) {
    final version = context.watch<DocumentsChangeNotifier>().version;
    if (_lastSeenVersion == -1) {
      _lastSeenVersion = version;
    } else if (version != _lastSeenVersion) {
      _lastSeenVersion = version;
      _homeDataFuture = _loadHomeData();
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refresh,
        color: AppColors.daisyBush,
        backgroundColor: AppColors.black,
        child: FutureBuilder<_HomeData>(
          future: _homeDataFuture,
          builder: (context, snapshot) {
            final isLoading = snapshot.connectionState != ConnectionState.done;
            final data = snapshot.data ?? const _HomeData(documents: [], scanCount: 0);

            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xxl),
              children: [
                HomeHeader(onSettingsTap: _openSettings),
                const SizedBox(height: AppSpacing.lg),
                const HomeHeroText(),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: HomeScanIllustration(
                    scanCount: data.scanCount,
                    onTap: _openScanTab,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Recent Activity',
                  style: AppTypography.title3.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator(color: AppColors.daisyBush)),
                  )
                else if (data.documents.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text(
                      'No scans yet — tap the illustration above to add one.',
                      style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                  )
                else
                  ...data.documents.map(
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

class _HomeData {
  const _HomeData({required this.documents, required this.scanCount});
  final List<Document> documents;
  final int scanCount;
}