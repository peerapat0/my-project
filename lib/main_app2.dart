import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:test/funeral_list/StartPage.dart'; // <-- สร้างไฟล์นี้ตามด้านบน

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(
    home: const StartPage(),
    debugShowCheckedModeBanner: false,
  ));
}
