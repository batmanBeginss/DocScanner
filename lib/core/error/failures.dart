import 'package:equatable/equatable.dart';

/// Base class for all domain-layer failures. Repositories return
/// `Either<Failure, T>` (via dartz) instead of throwing, so use cases and
/// the presentation layer can handle errors explicitly and exhaustively.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CameraFailure extends Failure {
  const CameraFailure([super.message = 'Could not access the camera.']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Could not read or write a file.']);
}

class ExportFailure extends Failure {
  const ExportFailure([super.message = 'Could not export the document.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local data.']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}
