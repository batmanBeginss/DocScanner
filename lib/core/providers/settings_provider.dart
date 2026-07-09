import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PdfQuality { low, medium, high }
enum ImageQuality { low, medium, high }
enum DefaultScanFilter { original, auto, blackAndWhite, grayscale, colorEnhance }

/// Persisted app settings from Section 8. PDF quality / image quality feed
/// into the export pipeline once it's rebuilt; default scan filter feeds
/// into the Crop/Filter screen once that's built. Wiring the persistence
/// now so those screens have something real to read/write into later.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs) {
    _pdfQuality = _readEnum(_pdfQualityKey, PdfQuality.values, PdfQuality.medium);
    _imageQuality = _readEnum(_imageQualityKey, ImageQuality.values, ImageQuality.medium);
    _defaultFilter = _readEnum(_defaultFilterKey, DefaultScanFilter.values, DefaultScanFilter.auto);
  }

  static const _pdfQualityKey = 'pdf_quality';
  static const _imageQualityKey = 'image_quality';
  static const _defaultFilterKey = 'default_scan_filter';

  final SharedPreferences _prefs;

  late PdfQuality _pdfQuality;
  late ImageQuality _imageQuality;
  late DefaultScanFilter _defaultFilter;

  PdfQuality get pdfQuality => _pdfQuality;
  ImageQuality get imageQuality => _imageQuality;
  DefaultScanFilter get defaultFilter => _defaultFilter;

  Future<void> setPdfQuality(PdfQuality quality) async {
    _pdfQuality = quality;
    await _prefs.setString(_pdfQualityKey, quality.name);
    notifyListeners();
  }

  Future<void> setImageQuality(ImageQuality quality) async {
    _imageQuality = quality;
    await _prefs.setString(_imageQualityKey, quality.name);
    notifyListeners();
  }

  Future<void> setDefaultFilter(DefaultScanFilter filter) async {
    _defaultFilter = filter;
    await _prefs.setString(_defaultFilterKey, filter.name);
    notifyListeners();
  }

  T _readEnum<T>(String key, List<T> values, T fallback) {
    final saved = _prefs.getString(key);
    return values.firstWhere((v) => (v as Enum).name == saved, orElse: () => fallback);
  }
}