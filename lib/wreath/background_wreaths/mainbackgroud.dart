import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // Import Firebase Storage
import 'package:test/wreath/background_wreaths/background.dart';
import 'package:test/wreath/background_wreaths/WreathFormPage2.dart';
class WreathListPage extends StatefulWidget {
  const WreathListPage({super.key});

  @override
  _WreathListPageState createState() => _WreathListPageState();
}

class _WreathListPageState extends State<WreathListPage> {
  List<Map<String, dynamic>> _wreaths = [];

  @override
  void initState() {
    super.initState();
    _loadWreaths(); // Load data from Firestore and Firebase Storage
  }

  Future<void> _loadWreaths() async {
    // Fetch data from Firestore
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('wreaths').get();
    List<Map<String, dynamic>> dataList = [];

    for (var doc in snapshot.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      String name = data['name']; // Wreath name
      int price = (data['price'] as num).toInt(); // Price

      // ใช้ image_url แทน imageFileName
      String? imageUrl = data['image_url']; // Get image URL directly from Firestore
      if (imageUrl == null || imageUrl.isEmpty) {
        print('No image URL found for "$name"');
        // ไม่มีภาพให้แสดง
        dataList.add({
          'name': name,
          'price': price,
          'imageUrl': null, // ไม่มีภาพให้แสดง
        });
      } else {
        // เพิ่มข้อมูลลงใน list โดยใช้ imageUrl จาก Firestore
        dataList.add({
          'name': name,
          'price': price,
          'imageUrl': imageUrl, // ใช้ URL จาก Firestore
        });
      }
    }

    setState(() {
      _wreaths = dataList; // Update UI
    });
  }

Future<void> _deleteWreath(String name) async {
  try {
    QuerySnapshot query = await FirebaseFirestore.instance
        .collection('wreaths')
        .where('name', isEqualTo: name)
        .get();

    if (query.docs.isEmpty) {
      throw Exception("No wreath found with name '$name'");
    }

    for (var doc in query.docs) {
      String? imagePath = doc['image_path'];
      print('Image path from Firestore: $imagePath');

      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          Reference storageRef = FirebaseStorage.instance.ref().child(imagePath);
          await storageRef.delete();
          print("Deleted image from Firebase Storage: $imagePath");
        } catch (e) {
          print("Error deleting image from Storage: $e");
        }
      } else {
        print("No image path found to delete");
      }

      await doc.reference.delete();
    }

    setState(() {
      _wreaths.removeWhere((wreath) => wreath['name'] == name);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Wreath deleted successfully')),
    );
  } catch (e) {
    print("Error deleting wreath: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error deleting wreath: $e')),
    );
  }
}




@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('พื้นหลัง'),
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) =>  WreathFormPage2()),
            ).then((_) => _loadWreaths()); // Reload data when returning from the form page
          },
        ),
      ],
    ),
    body: ListView.builder(
      itemCount: _wreaths.length,
      itemBuilder: (context, index) {
        var wreath = _wreaths[index];
        String? imageUrl = wreath['imageUrl'];

        return ListTile(
          title: Text(wreath['name']),
          subtitle: Text("฿${wreath['price']}"),
          leading: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                )
              : const Icon(Icons.image, size: 50),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ปุ่มแก้ไข
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WreathFormPage (wreathData: wreath),
                    ),
                  );
                  _loadWreaths(); // โหลดใหม่หลังกลับจากฟอร์ม
                },
              ),
              // ปุ่มลบ
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  bool? confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('ยืนยันการลบ'),
                      content: const Text('คุณแน่ใจหรือไม่ว่าต้องการลบพวงหรีดนี้?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('ยกเลิก'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('ลบ'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && wreath['name'] != null) {
                    _deleteWreath(wreath['name']);
                  }
                },
              ),
            ],
          ),
        );
      },
    ),
  );
}
}
