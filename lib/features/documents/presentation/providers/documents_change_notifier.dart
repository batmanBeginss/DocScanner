import 'package:flutter/foundation.dart';

/// Bumped whenever a document is added, so any screen watching it (Home's
/// Recent Activity, the Documents tab) knows to refetch from the database.
///
/// This replaces the earlier GlobalKey-based refresh, which only reached
/// HomeScreen and never reached DocumentsScreen — that's exactly why new
/// scans weren't showing up on the Documents tab until app restart.
class DocumentsChangeNotifier extends ChangeNotifier {
  int _version = 0;
  int get version => _version;

  void notifyDocumentsChanged() {
    _version++;
    notifyListeners();
  }
}