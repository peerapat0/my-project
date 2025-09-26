// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';
// import 'dart:io';
// import 'package:path_provider/path_provider.dart';

// class DatabaseHelper {
//   static Database? _database;
//   static final _dbName = 'wreaths.db';
//   static final _tableName = 'wreathtest';
//   static final _version = 1;

//   // ฟังก์ชันสำหรับการเปิดฐานข้อมูล
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     // ถ้าฐานข้อมูลยังไม่ได้เปิดจะเปิดใหม่
//     _database = await _initDatabase();
//     return _database!;
//   }

//   // ฟังก์ชันสำหรับสร้างฐานข้อมูล
//   Future<Database> _initDatabase() async {
//     var dbPath = await getDatabasesPath();
//     String path = '$dbPath/$_dbName'; // ตั้งชื่อและเส้นทางของฐานข้อมูล

//     // เปิดฐานข้อมูลพร้อมสร้างตาราง (onCreate จะถูกเรียกใช้เพียงครั้งแรก)
//     var db = await openDatabase(path, version: _version, onCreate: (db, version) async {
//       await db.execute('''
//         CREATE TABLE $_tableName (
//           id INTEGER PRIMARY KEY AUTOINCREMENT,
//           name TEXT,
//           price REAL,
//           image_path TEXT
//         )
//       ''');
//       print('Table $_tableName created');
//     });

//     // ตรวจสอบและสร้างตารางถ้ายังไม่มี
//     await checkAndCreateTable(db);

//     return db;
//   }

//   // 📌 เพิ่มฟังก์ชันตรวจสอบและสร้างตาราง
//   Future<void> checkAndCreateTable(Database db) async {
//     final result = await db.rawQuery(
//       "SELECT name FROM sqlite_master WHERE type='table' AND name='$_tableName'"
//     );
//     if (result.isEmpty) {
//       // ถ้าไม่พบตารางให้สร้างตารางใหม่
//       await db.execute('''
//         CREATE TABLE $_tableName (
//           id INTEGER PRIMARY KEY AUTOINCREMENT,
//           name TEXT,
//           price REAL,
//           image_path TEXT
//         )
//       ''');
//       print('Table $_tableName created manually');
//     } else {
//       print('Table $_tableName already exists');
//     }
//   }



//   // 📌 Add wreath with image path
//   Future<void> addWreath(Map<String, dynamic> wreathData) async {
//     final db = await database; // เปิดฐานข้อมูล
//     await db.insert(_tableName, wreathData);
//   }


//   // 📌 Get image path by id
// Future<String?> getImagePathByName(String name) async {
//   final db = await database;
//   List<Map<String, dynamic>> results = await db.query(
//     _tableName,
//     columns: ['image_path'],  // 🔄 เปลี่ยนจาก 'imagePath' เป็น 'image_path'
//     where: 'name = ?',
//     whereArgs: [name],
//   );
//   return results.isNotEmpty ? results.first['image_path'] as String? : null;
// }


// // 📌 Insert image info (ไม่ต้องกำหนด id เอง)
// Future<int> insertImage(String imagePath) async {
//   final db = await database;
//   return await db.insert(_tableName, {
//     'name': 'image',
//     'price': 0.0,
//     'image_path': imagePath,  // 🔄 ให้ตรงกับ column จริง
//   });
// }
//   // 📌 Insert image info (can be used to store image as placeholder or additional entry)


 
//   // ฟังก์ชันลบพวงหรีดจาก SQLite
//  Future<void> deleteWreathByName(String name) async {
//   final db = await database;
//   await db.delete(_tableName, where: 'name = ?', whereArgs: [name]);
// }



// }
