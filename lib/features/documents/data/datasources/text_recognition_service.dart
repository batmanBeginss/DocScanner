import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Wraps Google ML Kit's on-device text recognizer. Runs entirely on-device
/// — no network call, no API key, works offline.
class TextRecognitionService {
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Extracts text from a single image. Returns an empty string if no
  /// text was detected (not an error — just nothing found).
  Future<String> recognizeText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final result = await _recognizer.processImage(inputImage);
    return result.text;
  }

  /// Extracts text from several images and concatenates them, one section
  /// per source image — used when the user selects multiple images to
  /// save as a single combined text export.
  Future<String> recognizeTextFromMultiple(List<String> imagePaths) async {
    final buffer = StringBuffer();
    for (var i = 0; i < imagePaths.length; i++) {
      final text = await recognizeText(imagePaths[i]);
      if (imagePaths.length > 1) {
        buffer.writeln('--- Page ${i + 1} ---');
      }
      buffer.writeln(text.isEmpty ? '(No text detected on this page)' : text);
      if (i != imagePaths.length - 1) buffer.writeln();
    }
    return buffer.toString();
  }

  /// Call when the app no longer needs OCR (e.g. in a global dispose) to
  /// free the native recognizer resources. Not strictly required to call
  /// after every single use since the service is a long-lived singleton.
  void dispose() {
    _recognizer.close();
  }
}