import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../error/failures.dart';

/// Every use case takes exactly one [Params] object and returns
/// `Either<Failure, Type>`, wrapped in a Future. This keeps the calling
/// convention identical across the whole domain layer regardless of
/// feature, which is what makes DI registration mechanical.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Use for use cases that take no parameters (e.g. `GetOnboardingStatus`).
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
