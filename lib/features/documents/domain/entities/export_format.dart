enum ExportFormat { pdf, text, jpeg }

extension ExportFormatX on ExportFormat {
  String get label {
    switch (this) {
      case ExportFormat.pdf:
        return 'PDF';
      case ExportFormat.text:
        return 'TEXT';
      case ExportFormat.jpeg:
        return 'JPEG';
    }
  }

  String get fileExtension {
    switch (this) {
      case ExportFormat.pdf:
        return '.pdf';
      case ExportFormat.text:
        return '.txt';
      case ExportFormat.jpeg:
        return '.jpg';
    }
  }
}