import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/onboarding_repository.dart';

/// Returns true if the user has already been through onboarding.
/// The splash screen calls this to decide where to navigate next.
class GetOnboardingStatus implements UseCase<bool, NoParams> {
  GetOnboardingStatus(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) {
    return _repository.hasCompletedOnboarding();
  }
}
