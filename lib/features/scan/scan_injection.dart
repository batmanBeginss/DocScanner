import 'package:get_it/get_it.dart';
import 'data/image_processing_service.dart';

void initScanDependencies(GetIt sl) {
  sl.registerLazySingleton(() => ImageProcessingService());
}