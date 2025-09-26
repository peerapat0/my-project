import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';  // นำเข้า Firebase Storage
import 'package:test/admin/AdminPaymentPage.dart'; // นำเข้า AdminPaymentPage
import 'package:test/search/add_wreath_image_page.dart';
import 'dart:typed_data';  // สำหรับการจัดการข้อมูลของรูปภาพ
import 'package:test/Order/review_page.dart';
class WaitingForApprovalPage extends StatefulWidget {
  final String paymentId;
  final String addressId;
  final String jobId;
  final String? line1Text;  // ข้อความ Line 1
  final String? line2Text;  // ข้อความ Line 2
  final Uint8List combinedImageBytes;  // รูปภาพรวมที่ต้องการอัปโหลด

  const WaitingForApprovalPage({
    required this.paymentId, 
    required this.addressId, 
    required this.jobId,
    required this.combinedImageBytes,  // รับรูปภาพที่ต้องการอัปโหลด
    this.line1Text, 
    this.line2Text,
  });

  @override
  _WaitingForApprovalPageState createState() => _WaitingForApprovalPageState();
}

class _WaitingForApprovalPageState extends State<WaitingForApprovalPage> {
  bool _hasSavedImages = false;

  // ฟังก์ชันสำหรับบันทึกรูปภาพใน Firebase และข้อมูลลง Firestore
  void saveDataToFirestore() async {
    try {
      // อัปโหลดรูปภาพไปที่ Firebase Storage
      final imageUrl = await uploadImageToStorage(widget.combinedImageBytes);

      // สร้างเอกสารใหม่ใน Firestore
      await FirebaseFirestore.instance.collection('image_texts').add({
        'line1Text': widget.line1Text ?? '',
        'line2Text': widget.line2Text ?? '',
        'combinedImage': imageUrl,  // ใช้ URL ที่ได้จากการอัปโหลด
        'createdAt': FieldValue.serverTimestamp(),
        'jobId': widget.jobId,  // เพิ่ม jobId ลงในเอกสารเพื่อให้สามารถกรองได้ในอนาคต
        'addressId': widget.addressId,
      });
      print("📦 ข้อมูลบันทึกสำเร็จ");
    } catch (e) {
      print("❌ เกิดข้อผิดพลาดในการบันทึกข้อมูล: $e");
    }
  }

  // ฟังก์ชันอัปโหลดรูปภาพไปที่ Firebase Storage
  Future<String> uploadImageToStorage(Uint8List imageBytes) async {
    try {
      // สร้าง reference ของ Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('combined_images/${DateTime.now().millisecondsSinceEpoch}.png');

      // อัปโหลดไฟล์ภาพ
      await storageRef.putData(imageBytes);
      
      // รับ URL ของภาพที่อัปโหลด
      final imageUrl = await storageRef.getDownloadURL();
      return imageUrl;
    } catch (e) {
      print("❌ เกิดข้อผิดพลาดในการอัปโหลดภาพ: $e");
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("รอการยืนยัน")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payments')
            .doc(widget.paymentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final status = data['status'];

          // กรณีถูกยืนยัน
          if (status == 'confirmed' && !_hasSavedImages) {
              _hasSavedImages = true;
              saveDataToFirestore(); // บันทึกข้อมูลหลังจากสถานะเป็น confirmed

              Future.microtask(() async {
                if (mounted) {
                  await Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReviewPage(
                        addressId: widget.addressId,
                        jobId: widget.jobId,
                        paymentId: widget.paymentId,
                      ),
                    ),
                  );
                }
              });
            }


          // ✅ กรณีถูกปฏิเสธ
          if (status == 'rejected') {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 60),
                  SizedBox(height: 20),
                  Text(
                    '❌ สลิปไม่ถูกต้อง ไม่สามารถทำรายการได้',
                    style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // หรือจะกลับหน้าแรกก็ได้
                    },
                    child: Text('กลับ'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          // กรณีรอการตรวจสอบ
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  'กรุณารอแอดมินตรวจสอบการชำระเงิน...',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                // ElevatedButton(
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder: (context) => AdminPaymentPage(
                //           addressId: widget.addressId,
                //           jobId: widget.jobId,
                //           paymentId: widget.paymentId,
                //         ),
                //       ),
                //     );
                //   },
                //   child: const Text('กลับไปหน้าแอดมิน'),
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.blue,
                //   ),
                // ),
              ],
            ),
          );
        },
      ),
    );
  }
}
