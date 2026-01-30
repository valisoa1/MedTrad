// lib/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;
  static const String tableName = 'messages';

  // Ouvre ou crée la base
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chatbot.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Création de la table messages
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender TEXT,
        message TEXT,
        timestamp TEXT
      )
    ''');
  }

  // Insérer un message
  Future<int> insertMessage(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(tableName, data);
  }

  // Récupérer tous les messages
  Future<List<Map<String, dynamic>>> getMessages() async {
    final db = await database;
    return await db.query(tableName, orderBy: 'id ASC');
  }

  // Supprimer tout
  Future<void> clearMessages() async {
    final db = await database;
    await db.delete(tableName);
  }
}
