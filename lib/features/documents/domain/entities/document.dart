import 'package:equatable/equatable.dart';

/// Every saved document is a PDF now — the multi-format export picker
/// (image/text) was removed when the app pivoted to the Section 6 spec
/// ("Save as PDF" only). Keeping DocumentType as a single-value enum
/// rather than deleting it outright, in case a future version reintroduces
/// other export types — but nothing in the UI branches on it anymore.
enum DocumentType { pdf }

class Document extends Equatable {
  const Document({
    required this.id,
    required this.title,
    required this.filePath,
    required this.sizeBytes,
    required this.pageCount,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String filePath;
  final int sizeBytes;
  final int pageCount;
  final DateTime createdAt;

  DocumentType get type => DocumentType.pdf;

  @override
  List<Object?> get props => [id, title, filePath, sizeBytes, pageCount, createdAt];
}