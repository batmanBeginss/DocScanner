import 'package:dartz/dartz.dart' hide State;
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/documents_repository.dart';

class GetTotalScanCount implements UseCase<int, NoParams> {
  GetTotalScanCount(this._repository);

  final DocumentsRepository _repository;

  @override
  Future<Either<Failure, int>> call(NoParams params) {
    return _repository.getTotalScanCount();
  }
}