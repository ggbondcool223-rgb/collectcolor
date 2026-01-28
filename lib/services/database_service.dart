import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:get/get.dart';

class DatabaseService extends GetxService {
  static DatabaseService get to => Get.find();
  
  static const String _databaseName = 'collect_colors.db';
  static const int _databaseVersion = 1;
  
  Database? _database;
  
  // 表名
  static const String tableUserPublishedPalettes = 'user_published_palettes';
  static const String tableExclusivePalettes = 'exclusive_palettes';
  static const String tableFavorites = 'favorites';
  static const String tableSearchHistory = 'search_history';
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _initDatabase();
  }
  
  Future<void> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);
    
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // 用户发布的配色表
    await db.execute('''
      CREATE TABLE $tableUserPublishedPalettes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        top_bar_color INTEGER NOT NULL,
        background_color INTEGER NOT NULL,
        accent_color INTEGER NOT NULL,
        line_colors TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    
    // Exclusive palettes table
    await db.execute('''
      CREATE TABLE $tableExclusivePalettes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        gradient_colors TEXT NOT NULL,
        swatches TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    
    // 收藏表
    await db.execute('''
      CREATE TABLE $tableFavorites (
        id TEXT PRIMARY KEY,
        color_detail_id TEXT NOT NULL,
        color_detail_name TEXT NOT NULL,
        color_detail_data TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    
    // 搜索历史表
    await db.execute('''
      CREATE TABLE $tableSearchHistory (
        id TEXT PRIMARY KEY,
        keyword TEXT NOT NULL,
        search_time INTEGER NOT NULL
      )
    ''');
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 数据库升级逻辑
  }
  
  Database get database {
    if (_database == null) {
      throw Exception('Database not initialized');
    }
    return _database!;
  }
  
  // 用户发布的配色操作
  Future<void> insertUserPublishedPalette({
    required String id,
    required String title,
    required String description,
    required int topBarColor,
    required int backgroundColor,
    required int accentColor,
    required List<int> lineColors,
  }) async {
    await database.insert(
      tableUserPublishedPalettes,
      {
        'id': id,
        'title': title,
        'description': description,
        'top_bar_color': topBarColor,
        'background_color': backgroundColor,
        'accent_color': accentColor,
        'line_colors': lineColors.join(','),
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Map<String, dynamic>>> getAllUserPublishedPalettes() async {
    return await database.query(
      tableUserPublishedPalettes,
      orderBy: 'created_at DESC',
    );
  }
  
  Future<void> deleteUserPublishedPalette(String id) async {
    await database.delete(
      tableUserPublishedPalettes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // Exclusive palette operations
  Future<void> insertExclusivePalette({
    required String id,
    required String name,
    required List<int> gradientColors,
    required List<int> swatches,
  }) async {
    await database.insert(
      tableExclusivePalettes,
      {
        'id': id,
        'name': name,
        'gradient_colors': gradientColors.join(','),
        'swatches': swatches.join(','),
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Map<String, dynamic>>> getAllExclusivePalettes() async {
    return await database.query(
      tableExclusivePalettes,
      orderBy: 'created_at DESC',
    );
  }
  
  Future<void> deleteExclusivePalette(String id) async {
    await database.delete(
      tableExclusivePalettes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // 收藏操作
  Future<void> insertFavorite({
    required String id,
    required String colorDetailId,
    required String colorDetailName,
    required String colorDetailData,
  }) async {
    await database.insert(
      tableFavorites,
      {
        'id': id,
        'color_detail_id': colorDetailId,
        'color_detail_name': colorDetailName,
        'color_detail_data': colorDetailData,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Map<String, dynamic>>> getAllFavorites() async {
    return await database.query(
      tableFavorites,
      orderBy: 'created_at DESC',
    );
  }
  
  Future<void> deleteFavorite(String id) async {
    await database.delete(
      tableFavorites,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Future<bool> isFavorite(String colorDetailId) async {
    final result = await database.query(
      tableFavorites,
      where: 'color_detail_id = ?',
      whereArgs: [colorDetailId],
      limit: 1,
    );
    return result.isNotEmpty;
  }
  
  // 搜索历史操作
  Future<void> insertSearchHistory({
    required String id,
    required String keyword,
    required DateTime searchTime,
  }) async {
    // 先删除相同关键词的历史记录
    await database.delete(
      tableSearchHistory,
      where: 'keyword = ?',
      whereArgs: [keyword],
    );
    
    await database.insert(
      tableSearchHistory,
      {
        'id': id,
        'keyword': keyword,
        'search_time': searchTime.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    // 限制历史记录数量为20条
    final allHistory = await getAllSearchHistory();
    if (allHistory.length > 20) {
      final toDelete = allHistory.sublist(20);
      for (final item in toDelete) {
        await database.delete(
          tableSearchHistory,
          where: 'id = ?',
          whereArgs: [item['id']],
        );
      }
    }
  }
  
  Future<List<Map<String, dynamic>>> getAllSearchHistory() async {
    return await database.query(
      tableSearchHistory,
      orderBy: 'search_time DESC',
    );
  }
  
  Future<void> deleteSearchHistory(String id) async {
    await database.delete(
      tableSearchHistory,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Future<void> clearSearchHistory() async {
    await database.delete(tableSearchHistory);
  }
  
  @override
  Future<void> onClose() async {
    await _database?.close();
    super.onClose();
  }
}

