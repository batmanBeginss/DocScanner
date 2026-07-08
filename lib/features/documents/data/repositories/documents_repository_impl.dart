import 'dart:io';
import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../../domain/entities/document.dart';
import '../../domain/repositories/documents_repository.dart';
import '../datasources/documents_local_datasource.dart';
import '../models/document_model.dart';

class DocumentsRepositoryImpl implements DocumentsRepository {
  DocumentsRepositoryImpl(this._localDataSource);

  final DocumentsLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<Document>>> getRecentDocuments({int limit = 10}) async {
    try {
      final result = await _localDataSource.getRecentDocuments(limit: limit);
      return Right(result);
    } catch (_) {
      return const Left(CacheFailure('Could not load recent documents.'));
    }
  }

  @override
  Future<Either<Failure, int>> getTotalScanCount() async {
    try {
      final result = await _localDataSource.getTotalScanCount();
      return Right(result);
    } catch (_) {
      return const Left(CacheFailure('Could not load scan count.'));
    }
  }

  @override
  Future<Either<Failure, void>> addDocument(Document document) async {
    try {
      await _localDataSource.addDocument(DocumentModel.fromEntity(document));
      return const Right(null);
    } catch (_) {
      return const Left(CacheFailure('Could not save the document.'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDocument(Document document) async {
    try {
      final file = File(document.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _localDataSource.deleteDocument(document.id);
      return const Right(null);
    } catch (_) {
      return const Left(CacheFailure('Could not delete the document.'));
    }
  }

  @override
  Future<Either<Failure, void>> renameDocument(String id, String newTitle) async {
    try {
      await _localDataSource.updateTitle(id, newTitle);
      return const Right(null);
    } catch (_) {
      return const Left(CacheFailure('Could not rename the document.'));
    }
  }
}