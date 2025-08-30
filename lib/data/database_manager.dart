import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

import '../modele/redacteur.dart';

class DatabaseManager {
  DatabaseManager._internal();
  static final DatabaseManager instance = DatabaseManager._internal();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, 'magazine.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            email TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final maps = await db.query(
      'redacteurs',
      orderBy: 'nom COLLATE NOCASE, prenom COLLATE NOCASE',
    );
    return maps.map((m) => Redacteur.fromMap(m)).toList();
  }

  Future<int> insertRedacteur(Redacteur r) async {
    final db = await database;
    return db.insert('redacteurs', r.toMap(includeId: false));
  }

  Future<int> updateRedacteur(Redacteur r) async {
    final db = await database;
    if (r.id == null) throw ArgumentError('id manquant');
    return db.update(
      'redacteurs',
      r.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  Future<int> deleteRedacteur(int id) async {
    final db = await database;
    return db.delete('redacteurs', where: 'id = ?', whereArgs: [id]);
  }
}
