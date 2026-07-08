import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/documents/documents_injection.dart';
import '../../features/onboarding/onboarding_injection.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Register core services here (e.g. NetworkInfo, Logger) as they're built.

  initOnboardingDependencies(sl);
  initDocumentsDependencies(sl);
  // initScanDependencies(sl);
  // initSettingsDependencies(sl);
}