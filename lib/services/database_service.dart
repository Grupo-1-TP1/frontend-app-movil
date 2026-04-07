import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/savings_goal.dart';

class DatabaseService {
  static Database? _db;
  static const String _transactionsTable = 'transactions';
  static const String _goalsTable = 'savings_goals';

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'finance_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_transactionsTable (
        id TEXT PRIMARY KEY,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_goalsTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        currentAmount REAL NOT NULL,
        createdAt TEXT NOT NULL,
        deadline TEXT
      )
    ''');
  }

  // ── Transactions ──────────────────────────────────────────────────────────

  static Future<void> insertTransaction(Transaction t) async {
    final db = await database;
    await db.insert(
      _transactionsTable,
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Transaction>> fetchAllTransactions() async {
    final db = await database;
    final maps = await db.query(
      _transactionsTable,
      orderBy: 'date DESC',
    );
    return maps.map(Transaction.fromMap).toList();
  }

  static Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      _transactionsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ── Savings Goals ─────────────────────────────────────────────────────────

  static Future<void> insertGoal(SavingsGoal goal) async {
    final db = await database;
    await db.insert(
      _goalsTable,
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<SavingsGoal>> fetchAllGoals() async {
    final db = await database;
    final maps = await db.query(
      _goalsTable,
      orderBy: 'createdAt DESC',
    );
    return maps.map(SavingsGoal.fromMap).toList();
  }

  static Future<void> updateGoal(SavingsGoal goal) async {
    final db = await database;
    await db.update(
      _goalsTable,
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  static Future<void> deleteGoal(String id) async {
    final db = await database;
    await db.delete(
      _goalsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
