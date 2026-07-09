import '../../domain/entities/document.dart';

class DocumentModel extends Document {
  const DocumentModel({
    required super.id,
    required super.title,
    required super.filePath,
    required super.sizeBytes,
    required super.pageCount,
    required super.createdAt,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map) {
    return DocumentModel(
      id: map['id'] as String,
      title: map['title'] as String,
      filePath: map['filePath'] as String,
      sizeBytes: (map['sizeBytes'] as int?) ?? 0,
      pageCount: (map['pageCount'] as int?) ?? 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'sizeBytes': sizeBytes,
      'pageCount': pageCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DocumentModel.fromEntity(Document document) {
    return DocumentModel(
      id: document.id,
      title: document.title,
      filePath: document.filePath,
      sizeBytes: document.sizeBytes,
      pageCount: document.pageCount,
      createdAt: document.createdAt,
    );
  }
}