import 'package:flutter/foundation.dart';
import '../../../../core/di/injection_container.dart';
import '../../../documents/data/datasources/file_storage_service.dart';
import '../../../documents/domain/entities/export_format.dart';
import '../../../documents/domain/usecases/add_document.dart';
import '../../../documents/presentation/providers/documents_change_notifier.dart';

enum ExportStatus { idle, exporting, success, error }

class ExportProvider extends ChangeNotifier {
  ExportProvider({
    required this.imagePaths,
    required this.format,
  });

  final List<String> imagePaths;
  final ExportFormat format;

  String fileName = '';
  ExportStatus status = ExportStatus.idle;
  String? errorMessage;
  int savedCount = 0;

  void setFileName(String value) {
    fileName = value;
    notifyListeners();
  }

  String get _resolvedBaseName {
    final trimmed = fileName.trim();
    return trimmed.isEmpty ? 'Scan_${DateTime.now().millisecondsSinceEpoch}' : trimmed;
  }

  Future<void> export() async {
    status = ExportStatus.exporting;
    notifyListeners();

    try {
      final documents = await sl<FileStorageService>().save(
        sourcePaths: imagePaths,
        format: format,
        baseName: _resolvedBaseName,
      );

      for (final document in documents) {
        await sl<AddDocument>().call(document);
      }

      savedCount = documents.length;

      // This is the fix: tell every screen watching DocumentsChangeNotifier
      // (Home + Documents tab) that new data exists, so they refetch.
      sl<DocumentsChangeNotifier>().notifyDocumentsChanged();

      status = ExportStatus.success;
    } catch (_) {
      status = ExportStatus.error;
      errorMessage = 'Could not export the file. Try again.';
    }
    notifyListeners();
  }

  String get shareLink => 'https://quickscan.app/share/${DateTime.now().millisecondsSinceEpoch}';
}