import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class WreathFormPage extends StatefulWidget {
  final Map<String, dynamic>? wreathData;

  const WreathFormPage({super.key, this.wreathData});

  @override
  State<WreathFormPage> createState() => _WreathFormPageState();
}

class _WreathFormPageState extends State<WreathFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;

  File? _imageFile;      // เก็บไฟล์ภาพที่เลือก
  String? _imageUrl;     // URL รูปภาพจาก Firebase Storage
  String? _imagePath;    // path ของรูปใน Storage เพื่อใช้ลบรูปเก่า

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
        text: widget.wreathData != null ? widget.wreathData!['name'] : '');
    _priceController = TextEditingController(
        text: widget.wreathData != null ? widget.wreathData!['price'].toString() : '');

    _imageUrl = widget.wreathData != null ? widget.wreathData!['image_url'] : null;
    _imagePath = widget.wreathData != null ? widget.wreathData!['image_path'] : null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

 Future<Map<String, String>?> _uploadImage(File imageFile, {String? existingFilePath}) async {
  try {
    // ถ้ามี existingFilePath ให้ใช้ path เดิม เพื่อเขียนทับไฟล์เก่า
    // ถ้าไม่มีจะสร้างชื่อไฟล์ใหม่จาก timestamp
    String filePath = existingFilePath ?? 'wreath_images/${DateTime.now().millisecondsSinceEpoch.toString()}';

    final storageRef = FirebaseStorage.instance.ref().child(filePath);

    final uploadTask = storageRef.putFile(imageFile);
    final snapshot = await uploadTask;
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return {
      'url': downloadUrl,
      'path': filePath, // path ที่ถูกใช้ใน Firebase Storage
    };
  } catch (e) {
    print('Upload error: $e');
    return null;
  }
}

Future<void> _deleteOldImage() async {
  if (_imagePath != null && _imagePath!.isNotEmpty) {
    print('Trying to delete old image at path: $_imagePath');
    try {
      final ref = FirebaseStorage.instance.ref().child(_imagePath!);
      await ref.delete();
      print('Old image deleted: $_imagePath');
    } catch (e) {
      print('Error deleting old image: $e');
    }
  } else {
    print('No old image path to delete');
  }
}

Future<void> _saveWreath() async {
  if (_formKey.currentState!.validate()) {
    String name = _nameController.text.trim();
    int price = int.tryParse(_priceController.text.trim()) ?? 0;

    String? imageUrlToSave = _imageUrl;
    String? imagePathToSave = _imagePath;

    if (_imageFile != null) {
      // ลบรูปเก่า (ถ้ามี)
      await _deleteOldImage();

      // อัปโหลดรูปใหม่ โดยใช้ path เดิมถ้ามี เพื่อเขียนทับไฟล์เก่า
      final uploadResult = await _uploadImage(_imageFile!, existingFilePath: _imagePath);
      if (uploadResult != null) {
        imageUrlToSave = uploadResult['url'];
        imagePathToSave = uploadResult['path'];
      }
    }

    if (widget.wreathData != null) {
      // แก้ไขข้อมูล
      String oldName = widget.wreathData!['name'];
      QuerySnapshot query = await FirebaseFirestore.instance
          .collection('wreaths')
          .where('name', isEqualTo: oldName)
          .get();

      for (var doc in query.docs) {
        await doc.reference.update({
          'name': name,
          'price': price,
          'image_url': imageUrlToSave ?? '',
          'image_path': imagePathToSave ?? '',
        });
      }
    } else {
      // เพิ่มข้อมูลใหม่
      await FirebaseFirestore.instance.collection('wreaths').add({
        'name': name,
        'price': price,
        'image_url': imageUrlToSave ?? '',
        'image_path': imagePathToSave ?? '',
      });
    }

    if (!mounted) return;
    Navigator.pop(context);
  }
}



  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.wreathData != null ? 'แก้ไขพวงหรีด' : 'เพิ่มพวงหรีด'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: _imageFile != null
                    ? Image.file(_imageFile!, width: 150, height: 150, fit: BoxFit.cover)
                    : (_imageUrl != null && _imageUrl!.isNotEmpty)
                        ? Image.network(_imageUrl!, width: 150, height: 150, fit: BoxFit.cover)
                        : Container(
                            width: 150,
                            height: 150,
                            color: Colors.grey[300],
                            child: const Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                          ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'ชื่อพวงหรีด'),
                validator: (value) => value == null || value.isEmpty ? 'กรุณากรอกชื่อ' : null,
              ),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ราคา'),
                validator: (value) => value == null || value.isEmpty ? 'กรุณากรอกราคา' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveWreath,
                child: const Text('บันทึก'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
