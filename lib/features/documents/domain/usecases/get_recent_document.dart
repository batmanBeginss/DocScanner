import 'package:dartz/dartz.dart' hide State;
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/document.dart';
import '../repositories/documents_repository.dart';

class GetRecentDocumentsParams extends Equatable {
  const GetRecentDocumentsParams({this.limit = 10});
  final int limit;

  @override
  List<Object?> get props => [limit];
}

class GetRecentDocuments implements UseCase<List<Document>, GetRecentDocumentsParams> {
  GetRecentDocuments(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, List<Document>>> call(GetRecentDocumentsParams params) {
    return _repository.getRecentDocuments(limit: params.limit);
  }
}