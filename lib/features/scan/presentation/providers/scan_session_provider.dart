import 'dart:ui' show Offset;
import 'package:flutter/foundation.dart';
import '../../data/image_processing_service.dart';
import '../../domain/entities/scan_page.dart';

/// Holds every page in the current multi-page scan session, from first
/// capture through final PDF save. One instance per session — created
/// fresh in ScanScreen when the user starts scanning, cleared after save
/// or cancel.
class ScanSessionProvider extends ChangeNotifier {
  ScanSessionProvider(this._imageProcessingService);

  final ImageProcessingService _imageProcessingService;
  final List<ScanPage> _pages = [];

  List<ScanPage> get pages => List.unmodifiable(_pages);
  bool get isEmpty => _pages.isEmpty;
  int get pageCount => _pages.length;

  ScanPage addPage(String rawImagePath) {
    final page = ScanPage(id: DateTime.now().microsecondsSinceEpoch.toString(), rawImagePath: rawImagePath);
    _pages.add(page);
    notifyListeners();
    return page;
  }

  void removePage(String id) {
    _pages.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final page = _pages.removeAt(oldIndex);
    _pages.insert(newIndex, page);
    notifyListeners();
  }

  ScanPage? pageById(String id) {
    for (final page in _pages) {
      if (page.id == id) return page;
    }
    return null;
  }

  Future<void> cropPage({
    required String id,
    required Offset topLeft,
    required Offset topRight,
    required Offset bottomLeft,
    required Offset bottomRight,
  }) async {
    final page = pageById(id);
    if (page == null) return;

    final croppedPath = await _imageProcessingService.cropToQuad(
      sourcePath: page.rawImagePath,
      tlX: topLeft.dx,
      tlY: topLeft.dy,
      trX: topRight.dx,
      trY: topRight.dy,
      blX: bottomLeft.dx,
      blY: bottomLeft.dy,
      brX: bottomRight.dx,
      brY: bottomRight.dy,
    );

    page.croppedImagePath = croppedPath;
    page.finalImagePath = croppedPath;
    page.filter = ScanFilterType.original;
    notifyListeners();
  }



  Future<void> retakePage(String id, String newRawPath) async {
    final page = pageById(id);
    if (page == null) return;
    page.rawImagePath = newRawPath;
    page.croppedImagePath = null;
    page.finalImagePath = null;
    page.filter = ScanFilterType.original;
    notifyListeners();
  }

  Future<void> rotatePage(String id, {required bool clockwise}) async {
    final page = pageById(id);
    if (page == null) return;

    final rotated = await _imageProcessingService.rotate(page.displayPath, clockwise ? 90 : -90);

    if (page.croppedImagePath != null) {
      page.croppedImagePath = rotated;
      page.finalImagePath = rotated;
    } else {
      page.rawImagePath = rotated;
    }
    notifyListeners();
  }

  Future<void> applyFilter(String id, ScanFilterType filter) async {
    final page = pageById(id);
    if (page == null) return;

    final source = page.croppedImagePath ?? page.rawImagePath;
    final result = await _imageProcessingService.applyFilter(source, filter);
    page.finalImagePath = result;
    page.filter = filter;
    notifyListeners();
  }

  Future<void> applyFilterToPages(List<String> ids, ScanFilterType filter) async {
    for (final id in ids) {
      await applyFilter(id, filter);
    }
  }

  void clear() {
    _pages.clear();
    notifyListeners();
  }
}