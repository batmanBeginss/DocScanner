import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/document_model.dart';

abstract class DocumentsLocalDataSource {
  Future<List<DocumentModel>> getRecentDocuments({int limit = 10});
  Future<int> getTotalScanCount();
  Future<void> addDocument(DocumentModel document);
  Future<void> deleteDocument(String id);
  Future<void> updateTitle(String id, String title);
}

class SqfliteDocumentsLocalDataSource implements DocumentsLocalDataSource {
  static const _dbName = 'documents.db';
  static const _table = 'documents';

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            filePath TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<List<DocumentModel>> getRecentDocuments({int limit = 10}) async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'createdAt DESC', limit: limit);
    return rows.map(DocumentModel.fromMap).toList();
  }

  @override
  Future<int> getTotalScanCount() async {
    final db = await _database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $_table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<void> addDocument(DocumentModel document) async {
    final db = await _database;
    await db.insert(_table, document.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deleteDocument(String id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateTitle(String id, String title) async {
    final db = await _database;
    await db.update(_table, {'title': title}, where: 'id = ?', whereArgs: [id]);
  }
}