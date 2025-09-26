// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// class DatabaseHelper {
//   static final DatabaseHelper instance = DatabaseHelper._init();

//   static Database? _database;

//   DatabaseHelper._init();

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDB('wreath_images.db');
//     return _database!;
//   }

//   Future<Database> _initDB(String filePath) async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, filePath);
//     return await openDatabase(path, version: 1, onCreate: _createDB);
//   }

//   Future _createDB(Database db, int version) async {
//     const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
//     const textType = 'TEXT NOT NULL';

//     await db.execute('''
//       CREATE TABLE images (
//         id $idType,
//         addressId $textType,
//         imagePath $textType
//       )
//     ''');
//   }

//   // ฟังก์ชันบันทึกรูปภาพลงใน SQLite
//   Future<int> addImage(String addressId, String imagePath) async {
//     final db = await instance.database;
//     final data = {'addressId': addressId, 'imagePath': imagePath};
//     return await db.insert('images', data);
//   }

//   // ฟังก์ชันดึงข้อมูลรูปภาพตาม addressId
//   Future<List<Map<String, dynamic>>> getImagesByAddressId(String addressId) async {
//     final db = await instance.database;
//     return await db.query('images', where: 'addressId = ?', whereArgs: [addressId]);
//   }
// Future<void> deleteImage(String imagePath) async {
//   final db = await database;
//   await db.delete(
//     'images', // ชื่อตาราง
//     where: 'imagePath = ?', // เงื่อนไขการลบ
//     whereArgs: [imagePath], // ค่าที่ใช้ในเงื่อนไข
//   );
// }


// }

