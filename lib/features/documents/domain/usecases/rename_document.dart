import 'package:dartz/dartz.dart' hide State;
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/documents_repository.dart';

class RenameDocumentParams extends Equatable {
  const RenameDocumentParams({required this.id, required this.newTitle});
  final String id;
  final String newTitle;

  @override
  List<Object?> get props => [id, newTitle];
}

class RenameDocument implements UseCase<void, RenameDocumentParams> {
  RenameDocument(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, void>> call(RenameDocumentParams params) {
    return _repository.renameDocument(params.id, params.newTitle);
  }
}