import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/document.dart';
import '../repositories/documents_repository.dart';

class GetAllDocuments implements UseCase<List<Document>, NoParams> {
  GetAllDocuments(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, List<Document>>> call(NoParams params) {
    return _repository.getAllDocuments();
  }
}