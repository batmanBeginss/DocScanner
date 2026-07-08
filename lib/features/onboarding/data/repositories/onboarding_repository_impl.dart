import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_datasource.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, bool>> hasCompletedOnboarding() async {
    try {
      final result = await _localDataSource.hasCompletedOnboarding();
      return Right(result);
    } catch (_) {
      return const Left(CacheFailure('Could not read onboarding status.'));
    }
  }

  @override
  Future<Either<Failure, void>> completeOnboarding() async {
    try {
      await _localDataSource.completeOnboarding();
      return const Right(null);
    } catch (_) {
      return const Left(CacheFailure('Could not save onboarding status.'));
    }
  }
}
