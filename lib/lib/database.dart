import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('clothing_store.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        color TEXT NOT NULL,
        size TEXT NOT NULL,
        purchase_price REAL NOT NULL,
        sale_price REAL NOT NULL,
        stock INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        purchase_price REAL NOT NULL,
        discount REAL NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // ---------- Products ----------
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return db.insert('products', product.toMap());
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'name ASC');
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<Product?> getProductById(int id) async {
    final db = await database;
    final maps = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  // ---------- Sales ----------
  Future<int> insertSale(Sale sale) async {
    final db = await database;
    return db.insert('sales', sale.toMap());
  }

  Future<List<Sale>> getSalesByDate(String date) async {
    final db = await database;
    final maps = await db.query('sales',
        where: 'date = ?', whereArgs: [date], orderBy: 'id DESC');
    return maps.map((m) => Sale.fromMap(m)).toList();
  }

  Future<List<Sale>> getSalesBetween(String from, String to) async {
    final db = await database;
    final maps = await db.query(
      'sales',
      where: 'date >= ? AND date <= ?',
      whereArgs: [from, to],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((m) => Sale.fromMap(m)).toList();
  }

  // ---------- Expenses ----------
  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getExpensesByDate(String date) async {
    final db = await database;
    final maps = await db.query('expenses',
        where: 'date = ?', whereArgs: [date], orderBy: 'id DESC');
    return maps.map((m) => Expense.fromMap(m)).toList();
  }

  Future<List<Expense>> getExpensesBetween(String from, String to) async {
    final db = await database;
    final maps = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [from, to],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((m) => Expense.fromMap(m)).toList();
  }

  // ---------- Reports ----------
  Future<double> getTotalSales(String from, String to) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(total), 0) as s FROM sales WHERE date >= ? AND date <= ?',
      [from, to],
    );
    return (result.first['s'] as num).toDouble();
  }

  Future<double> getTotalGrossProfit(String from, String to) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM((unit_price - purchase_price) * quantity - discount), 0) as s FROM sales WHERE date >= ? AND date <= ?',
      [from, to],
    );
    return (result.first['s'] as num).toDouble();
  }

  Future<double> getTotalExpenses(String from, String to) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as s FROM expenses WHERE date >= ? AND date <= ?',
      [from, to],
    );
    return (result.first['s'] as num).toDouble();
  }

  Future<Map<String, dynamic>> getAllData() async {
    final db = await database;
    return {
      'products': await db.query('products'),
      'sales': await db.query('sales'),
      'expenses': await db.query('expenses'),
    };
  }
}
