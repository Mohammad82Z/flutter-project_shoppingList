import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shopping_list_app/models/list_model.dart';
import 'package:shopping_list_app/models/item_model.dart';
import 'package:shopping_list_app/models/category_model.dart';

/// هِلپر برای اتصال به دیتابیس و CRUD
class DatabaseHelper {
  static final instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('shopping.db');
    return _db!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    // نسخه -> 3 (افزودن pinned)
    return openDatabase(path,
        version: 3,
        onCreate: _createDB,
        onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dueDate TEXT,
        pinned INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        listId INTEGER NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        done INTEGER NOT NULL,
        FOREIGN KEY (listId) REFERENCES lists(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // اگر قبلاً نسخه پایینی بوده، ممکن است categories اضافه شده باشد
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE
        )
      ''');
    }
    if (oldVersion < 3) {
      // اضافه کردن ستون pinned به جدول lists برای کاربران قبلی
      try {
        await db.execute('ALTER TABLE lists ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0');
      } catch (e) {
        // اگر قبلاً اضافه شده بود یا خطایی بود، نادیده می‌گیریم
        // (sqlite اجازه‌ی اضافه کردن ستون با DEFAULT را می‌دهد)
      }
    }
  }

  // CRUD لیست‌ها
  Future<int> createList(ShoppingList list) async {
    final db = await instance.database;
    return db.insert('lists', list.toMap());
  }

  Future<List<ShoppingList>> getAllLists() async {
    final db = await instance.database;
    // پین‌شده‌ها بالاتر نشان داده شوند
    final result = await db.query('lists', orderBy: 'pinned DESC, id DESC');
    return result.map((m) => ShoppingList.fromMap(m)).toList();
  }

  Future<int> updateList(ShoppingList list) async {
    final db = await instance.database;
    return db.update('lists', list.toMap(), where: 'id = ?', whereArgs: [list.id]);
  }

  Future<int> deleteList(int id) async {
    final db = await instance.database;
    return db.delete('lists', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD آیتم‌ها
  Future<int> createItem(Item item) async {
    final db = await instance.database;
    return db.insert('items', item.toMap());
  }

  Future<List<Item>> getItemsByList(int listId) async {
    final db = await instance.database;
    final result = await db.query('items', where: 'listId = ?', whereArgs: [listId], orderBy: 'id ASC');
    return result.map((m) => Item.fromMap(m)).toList();
  }

  Future<int> updateItem(Item item) async {
    final db = await instance.database;
    return db.update('items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD دسته‌بندی‌ها
  Future<int> createCategory(Category c) async {
    final db = await instance.database;
    return db.insert('categories', c.toMap());
  }

  Future<List<Category>> getCategories() async {
    final db = await instance.database;
    final res = await db.query('categories', orderBy: 'name');
    return res.map((m) => Category.fromMap(m)).toList();
  }

  Future<int> updateCategory(Category c) async {
    final db = await instance.database;
    return db.update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    await db.close();
  }

    /// بازگرداندن مجموع quantity آیتم‌هایی که done = 1، گروه‌بندی شده بر اساس category
  Future<Map<String, int>> getPurchasedCountByCategory() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT category, SUM(quantity) as qty
      FROM items
      WHERE done = 1
      GROUP BY category
    ''');
    final Map<String, int> out = {};
    for (final row in result) {
      final k = row['category'] as String? ?? 'بدون دسته';
      // sqlite ممکنه مقدار عددی را به int یا toString بازگرداند؛ ایمن تبدیل می‌کنیم:
      final qty = row['qty'];
      final intVal = (qty is int) ? qty : int.tryParse(qty?.toString() ?? '0') ?? 0;
      out[k] = intVal;
    }
    return out;
  }

}
