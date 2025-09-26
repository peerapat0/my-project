import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // เพิ่มการใช้ Firebase Storage
import 'dart:typed_data'; // ใช้สำหรับการจัดการกับบิตของไฟล์

class FlowerFormPage extends StatefulWidget {
  const FlowerFormPage({super.key});

  @override
  _FlowerFormPageState createState() => _FlowerFormPageState();
}

class _FlowerFormPageState extends State<FlowerFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  bool _isLoading = false;
  File? _imageFile;
 Uint8List? _gifBytes; // ใช้สำหรับไฟล์ GIF
 // 📌 ฟังก์ชันเลือกภาพจากแกลเลอรี
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);

        // เช็คว่าเป็นไฟล์ GIF หรือไม่
        if (pickedFile.path.endsWith(".gif")) {
          // ใช้ฟังก์ชัน readAsBytes เพื่ออ่านไฟล์ GIF
          pickedFile.readAsBytes().then((bytes) {
            setState(() {
              _gifBytes = bytes;
            });
          });
        } else {
          _gifBytes = null; // ถ้าไม่ใช่ GIF รีเซ็ตค่า
        }
      });
      print("Selected image path: ${_imageFile!.path}");
    }
  }



  // 📌 ฟังก์ชันอัพโหลดภาพไปยัง Firebase Storage

Future<Map<String, String>?> _uploadImageToFirebase(File imageFile) async {
  try {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    Reference storageReference = FirebaseStorage.instance.ref().child('flower_images/$fileName');

    UploadTask uploadTask = storageReference.putFile(imageFile);
    TaskSnapshot taskSnapshot = await uploadTask.whenComplete(() => null);

    String downloadURL = await taskSnapshot.ref.getDownloadURL();
    print("Image uploaded to Firebase Storage: $downloadURL");

    return {
      'url': downloadURL,
      'path': 'flower_images/$fileName', // ส่ง path กลับมาด้วย
    };
  } catch (e) {
    print("Error uploading image: $e");
    return null;
  }
}

// 📌 ฟังก์ชันบันทึกข้อมูลลง Firestore (ในคอลเลกชัน 'flower')
Future<void> _saveForm() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isLoading = true;
  });

  try {
    String name = _nameController.text.trim();
    double price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    String? imageURL;
    String? imagePath;

    if (_imageFile != null) {
      // อัพโหลดภาพไปยัง Firebase Storage
      final uploadResult = await _uploadImageToFirebase(_imageFile!);
      if (uploadResult != null && uploadResult.containsKey('url') && uploadResult.containsKey('path')) {
        imageURL = uploadResult['url'];
        imagePath = uploadResult['path'];
      } else {
        throw Exception('Failed to upload image');
      }
    }

    // บันทึกข้อมูลลง Firestore
    await FirebaseFirestore.instance.collection('flower').add({
      'name': name,
      'price': price,
      'image_url': imageURL ?? '',  // ใช้ค่าว่างหากไม่มี URL
      'image_path': imagePath ?? '',  // ใช้ค่าว่างหากไม่มี path
    });

    // รีเซ็ตฟอร์ม
    _nameController.clear();
    _priceController.clear();
    setState(() {
      _imageFile = null;
      _gifBytes = null;
    });
    Navigator.pop(context);
  } catch (e) {
    print("Error saving form data: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error saving form: $e')),
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(title: const Text("เพิ่มข้อมูลดอกไม้")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "ชื่อดอกไม้"),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'กรุณากรอกชื่อดอกไม้' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "ราคา"),
                // keyboardType: TextInputType.number,
                validator: (value) =>
                    (value == null || value.isEmpty || double.tryParse(value) == null)
                        ? 'กรุณากรอกราคาที่ถูกต้อง'
                        : null,
              ),
              const SizedBox(height: 16),
              _imageFile != null
                  ? Image.file(_imageFile!, height: 150)
                  : const Text("ยังไม่ได้เลือกรูปภาพ"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text("เลือกรูปภาพ"),
              ),
              const SizedBox(height: 16),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _saveForm,
                      child: const Text('บันทึกข้อมูล'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
