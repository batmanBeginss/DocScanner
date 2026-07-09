enum ScanFilterType { original, auto, blackAndWhite, grayscale, colorEnhance }

extension ScanFilterTypeX on ScanFilterType {
  String get label {
    switch (this) {
      case ScanFilterType.original:
        return 'Original';
      case ScanFilterType.auto:
        return 'Auto';
      case ScanFilterType.blackAndWhite:
        return 'Black & White';
      case ScanFilterType.grayscale:
        return 'Grayscale';
      case ScanFilterType.colorEnhance:
        return 'Color Enhance';
    }
  }
}

class ScanPage {
  ScanPage({
    required this.id,
    required this.rawImagePath,
    this.croppedImagePath,
    this.finalImagePath,
    this.filter = ScanFilterType.original,
  });

  final String id;
  String rawImagePath;
  String? croppedImagePath;
  String? finalImagePath;
  ScanFilterType filter;

  String get displayPath => finalImagePath ?? croppedImagePath ?? rawImagePath;
}