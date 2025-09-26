import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FontSelectionPage extends StatefulWidget {
  const FontSelectionPage({Key? key}) : super(key: key);

  @override
  _FontSelectionPageState createState() => _FontSelectionPageState();
}

class _FontSelectionPageState extends State<FontSelectionPage> {
  // List of available local fonts (ต้องโหลดมาไว้ใน assets/fonts แล้วเพิ่มใน pubspec.yaml)
  final List<Map<String, String>> _fonts = [
   
    // ฟอนต์ไทย
    {'fontName': 'Sarabun (สารบัญ)', 'fontFamily': 'Sarabun'},
    {'fontName': 'Charm (ชาร์ม)', 'fontFamily': 'Charm'},
    {'fontName': 'Charmonman (ชาร์มอนแมน)', 'fontFamily': 'Charmonman'},
    {'fontName': 'Kanit (คานิษฐ์)', 'fontFamily': 'Kanit'},
    {'fontName': 'Chonburi ', 'fontFamily': 'Chonburi'},
    {'fontName': 'Srisakdi ', 'fontFamily': 'Srisakdi'},
    {'fontName': 'Domine ', 'fontFamily': 'Domine'},
    // {'fontName': 'InstrumentSerif ', 'fontFamily': 'InstrumentSerif'},
    
    
  ];

  List<String> selectedFonts = [];

  Future<void> _loadSelectedFonts() async {
    CollectionReference fontsCollection =
        FirebaseFirestore.instance.collection('selected_fonts');

    try {
      QuerySnapshot snapshot = await fontsCollection.get();
      List<String> loadedFonts = [];
      for (var doc in snapshot.docs) {
        loadedFonts.add(doc['fontName']);
      }

      setState(() {
        selectedFonts = loadedFonts;
      });
    } catch (e) {
      print("Error loading fonts: $e");
    }
  }

  void _toggleFontSelection(String font) {
    setState(() {
      if (selectedFonts.contains(font)) {
        selectedFonts.remove(font);
        _removeFontFromFirestore(font);
      } else {
        selectedFonts.add(font);
        _addFontToFirestore(font);
      }
    });
  }

  Future<void> _addFontToFirestore(String font) async {
    CollectionReference fontsCollection =
        FirebaseFirestore.instance.collection('selected_fonts');

    try {
      await fontsCollection.add({
        'fontName': font,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาดในการเพิ่มฟอนต์: $e')),
      );
    }
  }

  Future<void> _removeFontFromFirestore(String font) async {
    CollectionReference fontsCollection =
        FirebaseFirestore.instance.collection('selected_fonts');

    try {
      QuerySnapshot snapshot =
          await fontsCollection.where('fontName', isEqualTo: font).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาดในการลบฟอนต์: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSelectedFonts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เลือกฟอนต์'),
        automaticallyImplyLeading: false,
      ),
      body: ListView.builder(
        itemCount: _fonts.length,
        itemBuilder: (context, index) {
          var font = _fonts[index];
          String fontFamily = font['fontFamily'] ?? '';

          return ListTile(
            title: Text(
              font['fontName'] ?? '',
              style: TextStyle(fontFamily: fontFamily, fontSize: 18),
            ),
            subtitle: Text(
              'ตัวอย่างฟอนต์: ' + font['fontName']!,
              style: TextStyle(fontFamily: fontFamily),
            ),
            trailing: Checkbox(
              value: selectedFonts.contains(fontFamily),
              onChanged: (bool? value) {
                _toggleFontSelection(fontFamily);
              },
            ),
          );
        },
      ),
            bottomSheet: selectedFonts.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () async {
                    await _loadSelectedFonts(); // โหลดใหม่ถ้าต้องการ
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('บันทึกฟอนต์เรียบร้อย')),
                    );
                  },
                  child: const Text('ยืนยันการเลือกฟอนต์'),
                ),
              )
            : null,


    );
  }
}
