import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/entities/scan_page.dart';

class _CropParams {
  const _CropParams({
    required this.bytes,
    required this.tlX,
    required this.tlY,
    required this.trX,
    required this.trY,
    required this.blX,
    required this.blY,
    required this.brX,
    required this.brY,
  });
  final Uint8List bytes;
  final double tlX, tlY, trX, trY, blX, blY, brX, brY;
}

class _RotateParams {
  const _RotateParams({required this.bytes, required this.degrees});
  final Uint8List bytes;
  final int degrees;
}

class _FilterParams {
  const _FilterParams({required this.bytes, required this.filter});
  final Uint8List bytes;
  final ScanFilterType filter;
}

// Top-level functions (required by compute()) — each runs on a background
// isolate, so heavy pixel loops never block the UI thread. This is the
// fix for the app feeling slow/frozen during crop, rotate, and filter.

Uint8List _cropIsolate(_CropParams params) {
  final original = img.decodeImage(params.bytes);
  if (original == null) return params.bytes;
  final cropped = img.copyRectify(
    original,
    topLeft: img.Point(params.tlX, params.tlY),
    topRight: img.Point(params.trX, params.trY),
    bottomLeft: img.Point(params.blX, params.blY),
    bottomRight: img.Point(params.brX, params.brY),
  );
  return Uint8List.fromList(img.encodeJpg(cropped, quality: 90));
}

Uint8List _rotateIsolate(_RotateParams params) {
  final original = img.decodeImage(params.bytes);
  if (original == null) return params.bytes;
  final rotated = img.copyRotate(original, angle: params.degrees);
  return Uint8List.fromList(img.encodeJpg(rotated, quality: 90));
}

Uint8List _filterIsolate(_FilterParams params) {
  final original = img.decodeImage(params.bytes);
  if (original == null) return params.bytes;

  late final img.Image processed;
  switch (params.filter) {
    case ScanFilterType.original:
      processed = original;
    case ScanFilterType.auto:
      processed = img.adjustColor(original, contrast: 1.15, brightness: 1.05, saturation: 1.05);
    case ScanFilterType.grayscale:
      processed = img.grayscale(original);
    case ScanFilterType.colorEnhance:
      processed = img.adjustColor(original, contrast: 1.1, saturation: 1.35);
    case ScanFilterType.blackAndWhite:
      final gray = img.grayscale(original);
      final result = img.Image.from(gray);
      const level = 140;
      for (var y = 0; y < result.height; y++) {
        for (var x = 0; x < result.width; x++) {
          final pixel = result.getPixel(x, y);
          final value = pixel.r >= level ? 255 : 0;
          result.setPixelRgb(x, y, value, value, value);
        }
      }
      processed = result;
  }
  return Uint8List.fromList(img.encodeJpg(processed, quality: 90));
}

class ImageProcessingService {
  Future<String> cropToQuad({
    required String sourcePath,
    required double tlX,
    required double tlY,
    required double trX,
    required double trY,
    required double blX,
    required double blY,
    required double brX,
    required double brY,
  }) async {
    final bytes = await File(sourcePath).readAsBytes();
    final result = await compute(
      _cropIsolate,
      _CropParams(bytes: bytes, tlX: tlX, tlY: tlY, trX: trX, trY: trY, blX: blX, blY: blY, brX: brX, brY: brY),
    );
    return _writeTemp(result, prefix: 'cropped');
  }

  Future<String> rotate(String sourcePath, int degrees) async {
    final normalized = ((degrees % 360) + 360) % 360;
    if (normalized == 0) return sourcePath;
    final bytes = await File(sourcePath).readAsBytes();
    final result = await compute(_rotateIsolate, _RotateParams(bytes: bytes, degrees: normalized));
    return _writeTemp(result, prefix: 'rotated');
  }

  Future<String> applyFilter(String sourcePath, ScanFilterType filter) async {
    if (filter == ScanFilterType.original) return sourcePath;
    final bytes = await File(sourcePath).readAsBytes();
    final result = await compute(_filterIsolate, _FilterParams(bytes: bytes, filter: filter));
    return _writeTemp(result, prefix: 'filtered');
  }

  Future<String> _writeTemp(Uint8List bytes, {required String prefix}) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, '${prefix}_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await File(path).writeAsBytes(bytes);
    return path;
  }
}