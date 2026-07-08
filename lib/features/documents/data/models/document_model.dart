import '../../domain/entities/document.dart';

class DocumentModel extends Document {
  const DocumentModel({
    required super.id,
    required super.title,
    required super.type,
    required super.filePath,
    required super.createdAt,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map) {
    return DocumentModel(
      id: map['id'] as String,
      title: map['title'] as String,
      type: DocumentType.values.firstWhere(
            (t) => t.name == map['type'],
        orElse: () => DocumentType.doc,
      ),
      filePath: map['filePath'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'filePath': filePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DocumentModel.fromEntity(Document document) {
    return DocumentModel(
      id: document.id,
      title: document.title,
      type: document.type,
      filePath: document.filePath,
      createdAt: document.createdAt,
    );
  }
}