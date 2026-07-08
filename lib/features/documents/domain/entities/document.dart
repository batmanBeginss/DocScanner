import 'package:equatable/equatable.dart';

enum DocumentType { pdf, image, doc }

class Document extends Equatable {
  const Document({
    required this.id,
    required this.title,
    required this.type,
    required this.filePath,
    required this.createdAt,
  });

  final String id;
  final String title;
  final DocumentType type;

  /// Where the actual saved file lives on disk.
  final String filePath;

  final DateTime createdAt;

  @override
  List<Object?> get props => [id, title, type, filePath, createdAt];
}