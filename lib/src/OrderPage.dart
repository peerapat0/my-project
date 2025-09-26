import 'package:flutter/material.dart';
import 'package:test/search/SearchPage.dart';
import 'package:test/src/roleuser.dart';
import 'package:test/Order/backgrouds.dart';
import 'package:test/src/login.dart';

class OrderPage extends StatefulWidget {
  final String jobId;
  final String addressId;
  final String paymentId;

  const OrderPage({
    super.key,
    required this.jobId,
    required this.addressId,
    required this.paymentId,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> with SingleTickerProviderStateMixin {
  final Color backgroundColor = const Color.fromARGB(255, 78, 76, 76); // สีพื้นหลังอ่อน
  final Color sidebarColor = const Color.fromARGB(255, 26, 27, 28); // สี AppBar ที่คล้ายพื้นหลัง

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
    icon: const Icon(Icons.logout, color: Color.fromARGB(255, 255, 254, 254)),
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
                onPressed: () {
                  Navigator.of(context).pop(); // ปิด dialog
                },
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
        decoration: BoxDecoration(
          color: Color(0xFFFAFAFA), // ใช้สีพื้นหลังอ่อนๆ (สีเทาอ่อน)
        ),
        padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // จัดตำแหน่งในแนวตั้งให้ตรงกลาง
          children: [
            // แสดงข้อความแสดงความเสียใจ
            Container(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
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
              child: Text(
                'ขอแสดงความเสียใจอย่างสุดซึ้งต่อการจากไปของผู้วายชนม์\n\nเราขอเป็นกำลังใจให้กับทุกท่านในช่วงเวลานี้ หากต้องการความช่วยเหลือหรือต้องการคำแนะนำในการสั่งซื้อพวงหรีดเพื่อเคารพหรือไว้อาลัย สามารถใช้บริการของเราได้ทุกเมื่อ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 30), // เพิ่มช่องว่างระหว่างข้อความไว้อาลัยและปุ่ม

            // บล็อกปุ่ม
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.center,  // จัดตำแหน่งปุ่มให้ตรงกลาง
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    buildAnimatedCard(Icons.local_florist, 'สั่งซื้อพวงหรีด', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WreathSelectionPage(
                            jobId: widget.jobId,
                            addressId: widget.addressId,
                            paymentId: widget.paymentId,
                          ),
                        ),
                      );
                    }),
                    buildAnimatedCard(Icons.search, 'สถานที่จัดงาน', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddressListPagesearch(
                            jobId: widget.jobId,
                            addressId: widget.addressId,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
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
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
