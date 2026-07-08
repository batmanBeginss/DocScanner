import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/onboarding_repository.dart';

/// Called when the user taps "Get Started" on the onboarding screen.
class CompleteOnboarding implements UseCase<void, NoParams> {
  CompleteOnboarding(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return _repository.completeOnboarding();
  }
}
