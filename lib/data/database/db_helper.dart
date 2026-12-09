import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../models/app_models.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'kanaku_calc.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE calculation_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            calc_id TEXT NOT NULL,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            input_summary TEXT NOT NULL,
            result_summary TEXT NOT NULL,
            primary_value REAL,
            secondary_value REAL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE favorite_calculators (
            calc_id TEXT PRIMARY KEY,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE financial_goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            target_amount REAL NOT NULL,
            saved_amount REAL NOT NULL,
            target_years INTEGER NOT NULL,
            expected_return REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  // --- History ---
  Future<int> insertHistory(CalculationHistoryItem item) async {
    try {
      final db = await database;
      return await db.insert('calculation_history', item.toMap()..remove('id'));
    } catch (_) {
      return -1;
    }
  }

  Future<List<CalculationHistoryItem>> getHistory({String? category}) async {
    try {
      final db = await database;
      final rows = await db.query(
        'calculation_history',
        where: category == null || category == 'all' ? null : 'category = ?',
        whereArgs: category == null || category == 'all' ? null : [category],
        orderBy: 'id DESC',
        limit: 200,
      );
      return rows.map(CalculationHistoryItem.fromMap).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> deleteHistoryItem(int id) async {
    try {
      final db = await database;
      await db.delete('calculation_history', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    try {
      final db = await database;
      await db.delete('calculation_history');
    } catch (_) {}
  }

  // --- Favorites ---
  Future<Set<String>> getFavoriteIds() async {
    try {
      final db = await database;
      final rows = await db.query('favorite_calculators');
      return rows.map((r) => r['calc_id'] as String).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<bool> toggleFavorite(String calcId) async {
    try {
      final db = await database;
      final existing = await db.query(
        'favorite_calculators',
        where: 'calc_id = ?',
        whereArgs: [calcId],
      );
      if (existing.isNotEmpty) {
        await db.delete(
          'favorite_calculators',
          where: 'calc_id = ?',
          whereArgs: [calcId],
        );
        return false;
      } else {
        await db.insert('favorite_calculators', {
          'calc_id': calcId,
          'created_at': DateTime.now().toIso8601String(),
        });
        return true;
      }
    } catch (_) {
      return false;
    }
  }

  // --- Goals ---
  Future<int> insertGoal(FinancialGoal goal) async {
    try {
      final db = await database;
      return await db.insert('financial_goals', goal.toMap()..remove('id'));
    } catch (_) {
      return -1;
    }
  }

  Future<List<FinancialGoal>> getGoals() async {
    try {
      final db = await database;
      final rows = await db.query('financial_goals', orderBy: 'id DESC');
      return rows.map(FinancialGoal.fromMap).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> updateGoalSavedAmount(int id, double savedAmount) async {
    try {
      final db = await database;
      await db.update(
        'financial_goals',
        {'saved_amount': savedAmount},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (_) {}
  }

  Future<void> deleteGoal(int id) async {
    try {
      final db = await database;
      await db.delete('financial_goals', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
  }

  // --- Backup & Restore ---
  Future<String> exportBackupJson() async {
    final history = await getHistory();
    final favorites = await getFavoriteIds();
    final goals = await getGoals();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Kanaku Calc',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'favorites': favorites.toList(),
      'history': history.map((h) => h.toMap()..remove('id')).toList(),
      'goals': goals.map((g) => g.toMap()..remove('id')).toList(),
    });
  }

  Future<int> importBackupJson(String jsonStr) async {
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    final db = await database;
    int imported = 0;

    final favs = (decoded['favorites'] as List?)?.cast<String>() ?? [];
    for (final f in favs) {
      await db.insert(
        'favorite_calculators',
        {'calc_id': f, 'created_at': DateTime.now().toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    final historyList = (decoded['history'] as List?) ?? [];
    for (final item in historyList) {
      if (item is Map<String, dynamic>) {
        await db.insert('calculation_history', item..remove('id'));
        imported++;
      }
    }

    final goalsList = (decoded['goals'] as List?) ?? [];
    for (final g in goalsList) {
      if (g is Map<String, dynamic>) {
        await db.insert('financial_goals', g..remove('id'));
        imported++;
      }
    }
    return imported;
  }
}
