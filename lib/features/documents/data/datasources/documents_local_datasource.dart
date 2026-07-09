import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/document_model.dart';

abstract class DocumentsLocalDataSource {
  Future<List<DocumentModel>> getAllDocuments();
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
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            filePath TEXT NOT NULL,
            sizeBytes INTEGER NOT NULL DEFAULT 0,
            pageCount INTEGER NOT NULL DEFAULT 1,
            createdAt TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $_table ADD COLUMN sizeBytes INTEGER NOT NULL DEFAULT 0');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE $_table ADD COLUMN pageCount INTEGER NOT NULL DEFAULT 1');
          // The old `type` column (pdf/image/doc) is now meaningless since
          // every document is a PDF — left in place rather than dropped
          // (SQLite's DROP COLUMN support is version-dependent) but it's
          // simply never read or written to anymore.
        }
      },
    );
    return _db!;
  }

  @override
  Future<List<DocumentModel>> getAllDocuments() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'createdAt DESC');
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