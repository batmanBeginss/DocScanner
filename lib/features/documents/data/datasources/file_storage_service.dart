import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../domain/entities/document.dart';

class FileStorageService {
  Future<Document> savePdf({
    required List<String> sourcePaths,
    required String baseName,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(p.join(appDir.path, 'scans'));
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }

    final pdfDoc = pw.Document();
    for (final path in sourcePaths) {
      final bytes = await File(path).readAsBytes();
      final image = pw.MemoryImage(bytes);
      pdfDoc.addPage(pw.Page(build: (context) => pw.Center(child: pw.Image(image))));
    }

    final fileName = '$baseName.pdf';
    final destination = File(p.join(docsDir.path, fileName));
    final bytes = await pdfDoc.save();
    await destination.writeAsBytes(bytes);

    return Document(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: fileName,
      filePath: destination.path,
      sizeBytes: bytes.length,
      pageCount: sourcePaths.length,
      createdAt: DateTime.now(),
    );
  }
}