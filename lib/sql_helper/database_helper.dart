import 'package:sqflite/sqflite.dart' as sql;

class DatabaseHelper {
  static int? _currentUserId; // ✅ store the logged-in user's ID

  // Open or create database
  static Future<sql.Database> db() async {
    return sql.openDatabase(
      'borrowed_items.db',
      version: 3, // Update version if structure changes
      onCreate: (sql.Database database, int version) async {
        await createTables(database);
      },
      onUpgrade: (sql.Database database, int oldVersion, int newVersion) async {
        await database.execute("DROP TABLE IF EXISTS items");
        await database.execute("DROP TABLE IF EXISTS user");
        await createTables(database);
      },
    );
  }

  // ✅ Create both tables
  static Future<void> createTables(sql.Database database) async {
    await database.execute("""
      CREATE TABLE IF NOT EXISTS user(
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        idNumber TEXT NOT NULL,
        fullName TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    """);

    await database.execute("""
      CREATE TABLE IF NOT EXISTS items(
        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        userId INTEGER NOT NULL,
        itemName TEXT NOT NULL,
        personName TEXT NOT NULL,
        studentId TEXT NOT NULL,
        contact TEXT,
        dateBorrowed TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL DEFAULT 'Not Returned',
        createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES user(id)
      )
    """);
  }

  // ✅ User existence check
  static Future<List<Map<String, dynamic>>> checkIfUserExists(
    String idNumber,
    String fullName,
  ) async {
    final db = await DatabaseHelper.db();
    return await db.query(
      'user',
      where: 'idNumber = ? AND fullName = ?',
      whereArgs: [idNumber, fullName],
    );
  }

  // ✅ Add new user
  static Future<int> addUser(
    String idNumber,
    String fullName,
    String username,
    String password,
  ) async {
    final db = await DatabaseHelper.db();

    String titleName = fullName
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1).toLowerCase())
        .join(' ');

    final data = {
      'idNumber': idNumber,
      'fullName': titleName,
      'username': username,
      'password': password,
    };

    return await db.insert(
      'user',
      data,
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  // ✅ Login (used by LoginScreen)
  static Future<List<Map<String, dynamic>>> loginUser(
    String username,
    String password,
  ) async {
    final db = await DatabaseHelper.db();
    return await db.query(
      'user',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
  }

  // Fetch user by username (used to link Firebase email to local user)
  static Future<List<Map<String, dynamic>>> getUserByUsername(
    String username,
  ) async {
    final db = await DatabaseHelper.db();
    return await db.query(
      'user',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
  }

  // ✅ Remember logged-in user (used by LoginScreen)
  static Future<void> setCurrentUser(int? userId) async {
    _currentUserId = userId;
  }

  static int? getCurrentUserId() => _currentUserId;

  // ✅ Get current user info
  static Future<Map<String, dynamic>> getCurrentUser() async {
    if (_currentUserId == null) return {};
    final db = await DatabaseHelper.db();
    final result = await db.query(
      'user',
      where: 'id = ?',
      whereArgs: [_currentUserId],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : {};
  }

  // ✅ Update user profile
  static Future<int> updateUserProfile(
    int id,
    String fullName,
    String idNumber,
    String username,
  ) async {
    final db = await DatabaseHelper.db();

    String titleName = fullName
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1).toLowerCase())
        .join(' ');

    final data = {
      'fullName': titleName,
      'idNumber': idNumber,
      'username': username,
    };

    return await db.update('user', data, where: 'id = ?', whereArgs: [id]);
  }

  // ------------------- ITEMS CRUD -------------------

  static Future<int> addItem(
    String itemName,
    String personName,
    String studentId,
    String contact,
    String dateBorrowed,
    String dueDate,
    String notes,
  ) async {
    final db = await DatabaseHelper.db();
    if (_currentUserId == null) throw Exception('No user is logged in');

    final data = {
      'userId': _currentUserId,
      'itemName': itemName,
      'personName': personName,
      'studentId': studentId,
      'contact': contact,
      'dateBorrowed': dateBorrowed,
      'dueDate': dueDate,
      'notes': notes,
      'status': "Not Returned",
    };

    return await db.insert('items', data,
        conflictAlgorithm: sql.ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> getAllItems() async {
    final db = await DatabaseHelper.db();
    if (_currentUserId == null) return [];
    return await db.query(
      'items',
      where: 'userId = ?',
      whereArgs: [_currentUserId],
      orderBy: 'dueDate ASC',
    );
  }

  static Future<int> updateItemStatus(int id, String status) async {
    final db = await DatabaseHelper.db();
    final data = {'status': status};
    return await db.update('items', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateItem(int id, Map<String, dynamic> data) async {
    final db = await DatabaseHelper.db();
    return await db.update('items', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteItem(int id) async {
    final db = await DatabaseHelper.db();
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
