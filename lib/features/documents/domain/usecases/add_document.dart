import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/document.dart';
import '../repositories/documents_repository.dart';

class AddDocument implements UseCase<void, Document> {
  AddDocument(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, void>> call(Document params) {
    return _repository.addDocument(params);
  }
}