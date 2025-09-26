import 'package:flutter/material.dart';
import 'package:test/host/address_list_page.dart';
import 'package:test/src/login.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  final Color backgroundColor = const Color.fromARGB(255, 78, 76, 76);
  final Color sidebarColor = const Color.fromARGB(255, 26, 27, 28);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "เลือกเมนู",
          style: TextStyle(color: Color.fromARGB(255, 255, 246, 246)),
        ),
        backgroundColor: sidebarColor,
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text("ยืนยันการออกจากระบบ"),
                  content: const Text("คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?"),
                  actions: [
                    TextButton(
                      child: const Text("ยกเลิก"),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    TextButton(
                      child: const Text("ตกลง"),
                      onPressed: () {
                        Navigator.of(context).pop(); // ปิด dialog
                        // กลับไปหน้า login และเคลียร์ stack
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      },
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      body: Container(
        color: const Color(0xFFFAFAFA),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Text(
                'ขอแสดงความเสียใจอย่างสุดซึ้งต่อการจากไปของผู้วายชนม์\n\n'
                'เราขอเป็นกำลังใจให้กับทุกท่านในช่วงเวลานี้ หากต้องการความช่วยเหลือหรือต้องการคำแนะนำในการสั่งซื้อพวงหรีดเพื่อเคารพหรือไว้อาลัย สามารถใช้บริการของเราได้ทุกเมื่อ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // ปุ่มเดียวตรงกลาง
            Center(
              child: buildAnimatedCard(Icons.location_on, 'สร้างที่อยู่สถานที่จัดงาน', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddressListPage(jobId: ''),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAnimatedCard(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 250,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
