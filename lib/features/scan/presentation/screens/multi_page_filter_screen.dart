import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/scan_page.dart';
import '../providers/scan_session_provider.dart';
import 'pages_overview_screen.dart';

/// Single filter screen for the whole batch. Swipe between pages to
/// preview each one; tapping a filter chip applies it to the CURRENT page
/// only (live preview); "Apply to All Pages" propagates the current
/// page's chosen filter to every page in this batch.
class MultiPageFilterScreen extends StatefulWidget {
  const MultiPageFilterScreen({
    super.key,
    required this.pageIds,
    required this.isAddPageMode,
    required this.onSessionComplete,
  });

  final List<String> pageIds;
  final bool isAddPageMode;
  final VoidCallback onSessionComplete;

  @override
  State<MultiPageFilterScreen> createState() => _MultiPageFilterScreenState();
}

class _MultiPageFilterScreenState extends State<MultiPageFilterScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isApplying = false;

  Future<void> _selectFilter(ScanFilterType filter) async {
    final session = context.read<ScanSessionProvider>();
    final pageId = widget.pageIds[_currentIndex];

    setState(() => _isApplying = true);
    try {
      await session.applyFilter(pageId, filter);
    } catch (_) {
      _showMessage('Could not apply that filter — try again.');
    } finally {
      if (mounted) setState(() => _isApplying = false);
    }
  }

  Future<void> _applyToAll() async {
    final session = context.read<ScanSessionProvider>();
    final currentPage = session.pageById(widget.pageIds[_currentIndex]);
    if (currentPage == null) return;

    setState(() => _isApplying = true);
    try {
      await session.applyFilterToPages(widget.pageIds, currentPage.filter);
      _showMessage('Applied "${currentPage.filter.label}" to all ${widget.pageIds.length} pages.');
    } catch (_) {
      _showMessage('Could not apply the filter to all pages — try again.');
    } finally {
      if (mounted) setState(() => _isApplying = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.black),
    );
  }

  void _done() {
    final session = context.read<ScanSessionProvider>();
    if (widget.isAddPageMode) {
      // Pops every Capture/MultiPageCrop/MultiPageFilter screen this batch
      // pushed, revealing the ORIGINAL PagesOverviewScreen underneath —
      // it's watching the session reactively, so it refreshes on its own.
      Navigator.of(context).popUntil((route) => route.settings.name == PagesOverviewScreen.routeName);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          settings: const RouteSettings(name: PagesOverviewScreen.routeName),
          builder: (_) => ChangeNotifierProvider.value(
            value: session,
            child: PagesOverviewScreen(onSessionComplete: widget.onSessionComplete),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<ScanSessionProvider>();
    final currentPage = session.pageById(widget.pageIds[_currentIndex]);

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          'Filters — Page ${_currentIndex + 1} of ${widget.pageIds.length}',
          style: AppTypography.title3.copyWith(color: AppColors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.pageIds.length,
                  onPageChanged: (index) => setState(() => _currentIndex = index),
                  itemBuilder: (context, index) {
                    final page = session.pageById(widget.pageIds[index]);
                    if (page == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Image.file(File(page.displayPath), fit: BoxFit.contain),
                      ),
                    );
                  },
                ),
                if (_isApplying) const CircularProgressIndicator(color: AppColors.daisyBush),
              ],
            ),
          ),
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: ScanFilterType.values.map((filter) {
                final isSelected = currentPage?.filter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: _isApplying ? null : () => _selectFilter(filter),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: isSelected ? AppColors.daisyBush : AppColors.white.withValues(alpha: 0.15), width: 2),
                            color: AppColors.white.withValues(alpha: 0.06),
                          ),
                          child: Icon(_iconFor(filter), color: isSelected ? AppColors.daisyBush : AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(filter.label, style: AppTypography.caption2.copyWith(color: isSelected ? AppColors.white : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (widget.pageIds.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isApplying ? null : _applyToAll,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  ),
                  child: Text('Apply to All Pages', style: AppTypography.buttonMedium.copyWith(color: AppColors.white)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isApplying ? null : _done,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.daisyBush,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
                child: Text('Done', style: AppTypography.buttonLarge.copyWith(color: AppColors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(ScanFilterType filter) {
    switch (filter) {
      case ScanFilterType.original:
        return Icons.image_outlined;
      case ScanFilterType.auto:
        return Icons.auto_fix_high_outlined;
      case ScanFilterType.blackAndWhite:
        return Icons.contrast;
      case ScanFilterType.grayscale:
        return Icons.gradient;
      case ScanFilterType.colorEnhance:
        return Icons.palette_outlined;
    }
  }
}