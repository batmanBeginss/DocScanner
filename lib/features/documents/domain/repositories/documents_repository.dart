import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../entities/document.dart';

abstract class DocumentsRepository {
  Future<Either<Failure, List<Document>>> getRecentDocuments({int limit = 10});
  Future<Either<Failure, int>> getTotalScanCount();
  Future<Either<Failure, void>> addDocument(Document document);

  /// Deletes both the database row AND the underlying file on disk.
  /// Needs the full entity (not just an id) so the file path is known.
  Future<Either<Failure, void>> deleteDocument(Document document);

  Future<Either<Failure, void>> renameDocument(String id, String newTitle);
}