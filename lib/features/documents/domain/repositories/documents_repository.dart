import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../entities/document.dart';

abstract class DocumentsRepository {
  Future<Either<Failure, List<Document>>> getAllDocuments();
  Future<Either<Failure, int>> getTotalScanCount();
  Future<Either<Failure, void>> addDocument(Document document);
  Future<Either<Failure, void>> deleteDocument(Document document);
  Future<Either<Failure, void>> renameDocument(String id, String newTitle);
}