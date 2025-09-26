import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AdminPaymentPage extends StatefulWidget {
  final String paymentId;
  final String addressId;
  final String jobId;

  const AdminPaymentPage({
    required this.paymentId,
    required this.addressId,
    required this.jobId,
  });

  @override
  _AdminPaymentPageState createState() => _AdminPaymentPageState();
}

class _AdminPaymentPageState extends State<AdminPaymentPage> {
  Future<void> _verifyPayment(String paymentId) async {
    await FirebaseFirestore.instance
        .collection('payments')
        .doc(paymentId)
        .update({'status': 'confirmed'});
  }

  Future<void> _rejectPayment(String paymentId) async {
    await FirebaseFirestore.instance
        .collection('payments')
        .doc(paymentId)
        .update({'status': 'rejected'});
  }

  Future<void> _deletePayment(String paymentId, String? paymentSlipUrl) async {
    if (paymentSlipUrl != null && paymentSlipUrl.isNotEmpty) {
      try {
        final ref = FirebaseStorage.instance.refFromURL(paymentSlipUrl);
        await ref.delete();
      } catch (_) {}
    }
    await FirebaseFirestore.instance.collection('payments').doc(paymentId).delete();
  }

Widget _buildPaymentCard(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>;
  final paymentId = doc.id;
  final amount = data['totalPrice'];
  final status = data['status'];
  final paymentSlipUrl = data['paymentSlipUrl'];

  Color statusColor;
  String statusText;

  switch (status) {
    case 'confirmed':
      statusColor = Colors.green;
      statusText = '✅ ชำระเงินแล้ว';
      break;
    case 'rejected':
      statusColor = Colors.red;
      statusText = '❌ ถูกปฏิเสธ';
      break;
    default:
      statusColor = Colors.orange;
      statusText = '⌛ รอตรวจสอบ';
  }

  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 5,
    margin: const EdgeInsets.symmetric(vertical: 12),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💰 จำนวนเงิน: ${amount ?? "-"} บาท',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          Center(
            child: paymentSlipUrl != null && paymentSlipUrl.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: Image.network(paymentSlipUrl),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        paymentSlipUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                : const Icon(Icons.image, size: 100, color: Colors.grey),
          ),
          const SizedBox(height: 12),

          Text(statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              )),
          const SizedBox(height: 16),

          if (status == 'pending')
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('ยืนยัน'),
                  onPressed: () => _verifyPayment(paymentId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(100, 40),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.close),
                  label: const Text('ปฏิเสธ'),
                  onPressed: () => _rejectPayment(paymentId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    minimumSize: const Size(100, 40),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),

          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.delete),
              label: const Text('ลบ'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('ลบข้อมูล'),
                    content: const Text('คุณต้องการลบข้อมูลนี้หรือไม่?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('ยกเลิก')),
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _deletePayment(paymentId, paymentSlipUrl);
                        },
                        child: const Text('ลบ', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(150, 40),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}


  @override
Widget build(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isWide = screenWidth > 800;

  return Scaffold(
    appBar: AppBar(
  automaticallyImplyLeading: false, // ปิดปุ่มย้อนกลับ
  title: const Text("ตรวจสอบการชำระเงิน"),
),

    body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('payments')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        final pending = docs.where((d) => d['status'] == 'pending').toList();
        final completed = docs.where((d) => d['status'] != 'pending').toList();

        Widget buildSection(String title, List<DocumentSnapshot> items) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              ...items.map(_buildPaymentCard).toList(),
            ],
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: buildSection("📌 รอตรวจสอบ", pending)),
                    const SizedBox(width: 24),
                    Expanded(child: buildSection("✅ ตรวจสอบแล้ว", completed)),
                  ],
                )
              : ListView(
                  children: [
                    buildSection("📌 รอตรวจสอบ", pending),
                    const SizedBox(height: 20),
                    buildSection("✅ ตรวจสอบแล้ว", completed),
                  ],
                ),
        );
      },
    ),
  );
}
}