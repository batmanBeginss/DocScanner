String formatFileSize(int bytes) {
  if (bytes <= 0) return '0 KB';
  const suffixes = ['B', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var suffixIndex = 0;
  while (size >= 1024 && suffixIndex < suffixes.length - 1) {
    size /= 1024;
    suffixIndex++;
  }
  return '${size.toStringAsFixed(size >= 10 || suffixIndex == 0 ? 0 : 1)} ${suffixes[suffixIndex]}';
}