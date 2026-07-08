import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/onboarding_local_datasource.dart';
import 'data/repositories/onboarding_repository_impl.dart';
import 'domain/repositories/onboarding_repository.dart';
import 'domain/usecases/complete_onboarding.dart';
import 'domain/usecases/get_onboarding_status.dart';

/// Registers everything the onboarding feature needs. Called once from
/// `injection_container.dart`.
void initOnboardingDependencies(GetIt sl) {
  // Data sources
  sl.registerLazySingleton<OnboardingLocalDataSource>(
    () => OnboardingLocalDataSourceImpl(sl<SharedPreferences>()),
  );

  // Repository
  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(sl<OnboardingLocalDataSource>()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetOnboardingStatus(sl<OnboardingRepository>()));
  sl.registerLazySingleton(() => CompleteOnboarding(sl<OnboardingRepository>()));
}
