import 'package:flutter/material.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import 'document_sort_sheet.dart';

enum DocumentSortOption { date, name, size }

extension DocumentSortOptionX on DocumentSortOption {
  String get label {
    switch (this) {
      case DocumentSortOption.date:
        return 'Date';
      case DocumentSortOption.name:
        return 'Name';
      case DocumentSortOption.size:
        return 'Size';
    }
  }
}

/// Search field with the sort control folded into its trailing icon —
/// tapping it opens showDocumentSortSheet rather than showing a separate
/// row of chips below the search bar.
class DocumentSearchSortBar extends StatelessWidget {
  const DocumentSearchSortBar({
    super.key,
    required this.searchController,
    required this.sortOption,
    required this.onSortChanged,
  });

  final TextEditingController searchController;
  final DocumentSortOption sortOption;
  final ValueChanged<DocumentSortOption> onSortChanged;

  Future<void> _openSortSheet(BuildContext context) async {
    final selected = await showDocumentSortSheet(context, current: sortOption);
    if (selected != null) {
      onSortChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSearchField(
      controller: searchController,
      hintText: 'Search your document',
      onFilterTap: () => _openSortSheet(context),
    );
  }
}