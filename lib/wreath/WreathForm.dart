import 'package:flutter/material.dart';
import 'package:test/wreath/background_wreaths/mainbackgroud.dart';
import 'package:test/wreath/floral_wreaths/mainfloral.dart';
import 'package:test/wreath/flower_shape_wreaths/mainflower.dart';
import 'package:test/admin/AdminPaymentPage.dart';
import 'package:test/admin/adminReviewPage.dart';
import 'package:test/admin/loginadmin.dart';
import 'package:test/admin/AdminJobsPage.dart';
import 'package:test/admin/AddAdvertisementPage .dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/admin/Dropdown.dart';

class WreathDashboardPage extends StatefulWidget {
  const WreathDashboardPage({super.key});

  @override
  State<WreathDashboardPage> createState() => _WreathDashboardPageState();
}

class _WreathDashboardPageState extends State<WreathDashboardPage> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    DashboardContent(),
    FontSelectionPage(),
    WreathListPage(),
    WreathListPageflowers(),
    AdminPaymentPage(addressId: '', jobId: '', paymentId: ''),
    ShowReviewsPage(),
    AdminJobsPage(),
    AddAdvertisementPage (),
    AdminSlideshowSpeedPage (),
   
  ];

  final List<String> menuTitles = [
    'แดชบอร์ด',
    'ฟอนต์หนังสือ',
    'พื้นหลังพวงหรีด',
    'ดอกไม้พวงหรีด',
    'ตรวจสอบเงิน',
    'รีวิวลูกค้า',
    'รายการที่อยู่งาน',
    'เพิ่มโฆษณา',
    'ปรับความเร็วการเล่นสไลด์',

  ];

  final List<IconData> menuIcons = [
    Icons.dashboard,
    Icons.font_download,
    Icons.image,
    Icons.local_florist,
    Icons.payment,
    Icons.rate_review,
    Icons.location_city,
    Icons.sell,
    Icons.play_circle_fill
  ];

  // Controller สำหรับ Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // เชื่อมต่อกับ key
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 113, 98, 72),
         title: const Text(
            "รายละเอียดทั้งหมด",
            style: TextStyle(
              color: Colors.white, // เปลี่ยนสีข้อความเป็นขาว
              fontSize: 30, // กำหนดขนาดตัวอักษร
            ),
          ),

        leading: IconButton(
          icon: const Icon(Icons.menu),
           color: const Color.fromARGB(255, 255, 255, 255),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer(); // เปิด Drawer เมื่อคลิกที่ไอคอน
          },
        ),
      ),
      drawer: Drawer(  // เมนูด้านซ้าย
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    child: Icon(Icons.account_circle, size: 50, color: const Color.fromARGB(255, 113, 98, 72)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                  'พวงหรีดดิจิตอล',
                  style: TextStyle(
                    fontSize: 24,  // ขนาดใหญ่ขึ้น
                    fontWeight: FontWeight.w900,  // ใช้ความหนาที่มากขึ้น
                    color: const Color.fromARGB(255, 255, 255, 255),  // สีขาว
                    letterSpacing: 2,  // ระยะห่างระหว่างตัวอักษร
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black.withOpacity(0.5),
                        offset: Offset(3.0, 3.0),
                      ),
                    ],
                  ),
                ),

                ],
              ),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 210, 187, 150),
              ),
            ),
            for (int i = 0; i < menuTitles.length; i++)
              ListTile(
                leading: Icon(menuIcons[i], color: const Color.fromARGB(255, 170, 144, 61)),
                title: Text(menuTitles[i], style: TextStyle(color: Colors.black87)),
                onTap: () {
                  setState(() {
                    selectedIndex = i; // เปลี่ยนค่า selectedIndex เมื่อเลือกเมนู
                  });
                  Navigator.of(context).pop(); // ปิด Drawer เมื่อเลือกเมนู
                },
              ),
            const Divider(),
 ListTile(
  leading: Icon(Icons.exit_to_app, color: const Color.fromARGB(255, 180, 159, 76)),
  title: const Text('ออกจากระบบ', style: TextStyle(color: Colors.black87)),
  onTap: () {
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
              child: const Text("ออกจากระบบ"),
              onPressed: () {
                Navigator.of(context).pop(); // ปิด dialog
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => AdminLoginPage()),
                  (route) => false, // ลบเส้นทางทั้งหมดก่อนหน้า
                );
              },
            ),
          ],
        );
      },
    );
  },
),

          ],
        ),
      ),
      body: Row(
        children: [
          // ส่วนเนื้อหาหลัก
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: pages[selectedIndex], // แสดงหน้าตามการเลือกเมนู
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  _DashboardContentState createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  int orderCount = 0;
  int paymentPendingCount = 0;
  int reviewCount = 0;
  int locationCount =0;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    final imageTextsSnapshot = await FirebaseFirestore.instance.collection('image_texts').get();
    final paymentsSnapshot = await FirebaseFirestore.instance.collection('payments').get();
    final reviewsSnapshot = await FirebaseFirestore.instance.collection('reviews').get();
    final locationSnapshot = await FirebaseFirestore.instance.collection('addresses').get();

    setState(() {
      orderCount = imageTextsSnapshot.docs.length;
      paymentPendingCount = paymentsSnapshot.docs.length;
      reviewCount = reviewsSnapshot.docs.length;
      locationCount = locationSnapshot.docs.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "",
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            DashboardCard(title: "คำสั่งซื้อทั้งหมด", value: "$orderCount"),
            DashboardCard(title: "ชำระเงิน", value: "$paymentPendingCount"),
            DashboardCard(title: "รีวิวทั้งหมด", value: "$reviewCount"),
            DashboardCard(title: "รายการที่อยู่งานทั้งหมด", value: "$locationCount"),
          ],
        ),
      ],
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;

  const DashboardCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 113, 98, 72), // พื้นหลังสีดำ
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 0, 0, 0), // เงาสีดำ
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white, // สีตัวหนังสือเป็นสีขาว
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white, // สีตัวหนังสือเป็นสีขาว
            ),
          ),
        ],
      ),
    );
  }
}

