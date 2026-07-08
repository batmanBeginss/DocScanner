import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../domain/entities/document.dart';
import '../../domain/entities/export_format.dart';
import 'text_recognition_service.dart';

class FileStorageService {
  FileStorageService(this._textRecognitionService);

  final TextRecognitionService _textRecognitionService;

  Future<List<Document>> save({
    required List<String> sourcePaths,
    required ExportFormat format,
    required String baseName,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(p.join(appDir.path, 'scans'));
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }

    switch (format) {
      case ExportFormat.pdf:
        return [await _saveAsPdf(sourcePaths, docsDir, baseName)];
      case ExportFormat.jpeg:
        return _saveAsJpeg(sourcePaths, docsDir, baseName);
      case ExportFormat.text:
        return [await _saveAsExtractedText(sourcePaths, docsDir, baseName)];
    }
  }

  Future<Document> _saveAsPdf(List<String> sourcePaths, Directory docsDir, String baseName) async {
    final pdfDoc = pw.Document();
    for (final path in sourcePaths) {
      final bytes = await File(path).readAsBytes();
      final image = pw.MemoryImage(bytes);
      pdfDoc.addPage(pw.Page(build: (context) => pw.Center(child: pw.Image(image))));
    }

    final fileName = '$baseName.pdf';
    final destination = File(p.join(docsDir.path, fileName));
    await destination.writeAsBytes(await pdfDoc.save());

    return Document(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: fileName,
      type: DocumentType.pdf,
      filePath: destination.path,
      createdAt: DateTime.now(),
    );
  }

  Future<List<Document>> _saveAsJpeg(List<String> sourcePaths, Directory docsDir, String baseName) async {
    final documents = <Document>[];
    for (var i = 0; i < sourcePaths.length; i++) {
      final suffix = sourcePaths.length > 1 ? '_${i + 1}' : '';
      final fileName = '$baseName$suffix.jpg';
      final destination = File(p.join(docsDir.path, fileName));
      await File(sourcePaths[i]).copy(destination.path);

      documents.add(Document(
        id: '${DateTime.now().microsecondsSinceEpoch}_$i',
        title: fileName,
        type: DocumentType.image,
        filePath: destination.path,
        createdAt: DateTime.now(),
      ));
    }
    return documents;
  }

  /// Real OCR now, via Google ML Kit — runs on-device, extracts actual
  /// text from the image(s), and saves it as a single .txt file.
  Future<Document> _saveAsExtractedText(List<String> sourcePaths, Directory docsDir, String baseName) async {
    final extractedText = await _textRecognitionService.recognizeTextFromMultiple(sourcePaths);

    final fileName = '$baseName.txt';
    final destination = File(p.join(docsDir.path, fileName));
    await destination.writeAsString(extractedText);

    return Document(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: fileName,
      type: DocumentType.doc,
      filePath: destination.path,
      createdAt: DateTime.now(),
    );
  }
}