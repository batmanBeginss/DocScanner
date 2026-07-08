import 'package:get_it/get_it.dart';
import 'data/datasources/documents_local_datasource.dart';
import 'data/datasources/file_storage_service.dart';
import 'data/datasources/text_recognition_service.dart';
import 'data/repositories/documents_repository_impl.dart';
import 'domain/repositories/documents_repository.dart';
import 'domain/usecases/add_document.dart';
import 'domain/usecases/delete_document.dart';
import 'domain/usecases/get_recent_document.dart';
import 'domain/usecases/get_total_scan_count.dart';
import 'domain/usecases/rename_document.dart';
import 'presentation/providers/documents_change_notifier.dart';

void initDocumentsDependencies(GetIt sl) {
  sl.registerLazySingleton<DocumentsLocalDataSource>(
        () => SqfliteDocumentsLocalDataSource(),
  );

  sl.registerLazySingleton<DocumentsRepository>(
        () => DocumentsRepositoryImpl(sl<DocumentsLocalDataSource>()),
  );

  sl.registerLazySingleton(() => TextRecognitionService());
  sl.registerLazySingleton(() => FileStorageService(sl<TextRecognitionService>()));

  sl.registerLazySingleton(() => GetRecentDocuments(sl<DocumentsRepository>()));
  sl.registerLazySingleton(() => GetTotalScanCount(sl<DocumentsRepository>()));
  sl.registerLazySingleton(() => AddDocument(sl<DocumentsRepository>()));
  sl.registerLazySingleton(() => DeleteDocument(sl<DocumentsRepository>()));
  sl.registerLazySingleton(() => RenameDocument(sl<DocumentsRepository>()));

  sl.registerLazySingleton(() => DocumentsChangeNotifier());
}