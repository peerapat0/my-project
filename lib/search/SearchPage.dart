import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/search/add_wreath_image_page.dart';
import 'package:test/Order/backgrouds.dart';
import 'package:test/src/OrderPage.dart';
import 'package:google_fonts/google_fonts.dart';

class AddressListPagesearch extends StatefulWidget {
  final String jobId;
  final double totalPrice;
  final String addressId;

  AddressListPagesearch({
    super.key,
    this.jobId = '',
    this.totalPrice = 0.0,
    required this.addressId,
  });

  @override
  _AddressListPageState createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPagesearch> {
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _currentAddressId = '';

  void _updateSearchQuery(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  @override
  void initState() {
    super.initState();
    _currentAddressId = widget.addressId;
  }

  @override
  void didUpdateWidget(covariant AddressListPagesearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.addressId != oldWidget.addressId) {
      setState(() {
        _currentAddressId = widget.addressId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("รายการที่อยู่งาน", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderPage(
                  addressId: '',
                  jobId: '',
                  paymentId: '',
                ),
              ),
            );
          },
        ),
      ),
      body: Container(
        padding: EdgeInsets.all(10),
        color: Colors.white,
        child: Column(
          children: [
            // Message about selecting address before wreath
            Container(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.yellow[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[800]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'โปรดเลือกที่อยู่งานก่อนเลือกพวงหรีด',
                      style: TextStyle(
                        color: Colors.orange[800],
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),

            // Search bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'ค้นหาสถานที่/ชื่อผู้วายชนม์',
                  prefixIcon: Icon(Icons.search, color: Colors.black87),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: _updateSearchQuery,
              ),
            ),

            // List of addresses
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('addresses')
                    .where('deceased_name', isGreaterThanOrEqualTo: _searchQuery)
                    .where('deceased_name', isLessThanOrEqualTo: _searchQuery + '\uf8ff')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  var addressesFromFirestore = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: addressesFromFirestore.length,
                    itemBuilder: (context, index) {
                      var addressFirestore = addressesFromFirestore[index];
                      var address = addressFirestore.data();

                      return Card(
                        color: Colors.grey[100],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 1,
                        child: ListTile(
                          title: Text(
                            address['deceased_name'] ?? "ไม่ระบุ",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            address['location'] ?? "ไม่ระบุ",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddressDetailPage(
                                  addressId: addressFirestore.id,
                                  deceasedName: address['deceased_name'],
                                  addressData: address,
                                  jobId: widget.jobId,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class AddressDetailPage extends StatelessWidget {
  final String addressId;
  final String? deceasedName;
  final String jobId;  // รับ jobId ที่นี่
  final Map<String, dynamic> addressData;

  AddressDetailPage({
    required this.addressId,
    this.jobId = '',  // ตั้งค่า default value สำหรับ jobId
    this.deceasedName,
    required this.addressData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("รายละเอียดของ $deceasedName", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: EdgeInsets.all(16),
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wrap the entire content in one block
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF333333), // Dark color, not too dark
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26, // Shadow for elevated effect
                      offset: Offset(0, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("📍 ข้อมูลสถานที่"),
                    _infoRow("ชื่อสถานที่", addressData['name'] ?? "ไม่ระบุ"),
                    _infoRow("สถานที่", addressData['location'] ?? "ไม่ระบุ"),

                    SizedBox(height: 10),

                    _sectionTitle("🕊 ข้อมูลผู้วายชนม์"),
                    _infoRow("ชื่อ", addressData['deceased_name'] ?? "ไม่ระบุ"),
                    _infoRow("อายุ", "${addressData['deceased_age'] ?? '0'} ปี"),

                    SizedBox(height: 10),

                    _sectionTitle("📅 กำหนดการพิธี"),
                    _infoList("กำหนดการ", addressData['ceremony_schedule']),
                    _infoList("กิจกรรมพิธี", addressData['ceremony_activity']),

                    SizedBox(height: 10),

                    _sectionTitle("👥 เจ้าภาพงาน"),
                    _infoRow("เจ้าภาพ", addressData['hosts'] ?? "ไม่ระบุ"),
                    _infoRow("การแต่งกาย", addressData['dress_code'] ?? "ไม่ระบุ"),
                    _infoRow("เบอร์โทร", addressData['contact'] ?? "ไม่ระบุ"),
                    _infoRow("วันที่", addressData['date'] ?? "ไม่ระบุ"),
                    _infoRow("ศาลาที่", addressData['wat_name'] ?? "ไม่ระบุ"),

                    // ElevatedButton at the center of the screen
                    SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 255, 237, 237),
                          foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DisplayImagesPage(
                                jobId: jobId,  // ใช้ jobId ที่ส่งมาจาก AddressListPagesearch
                                addressId: addressId,
                                paymentId: '',
                              ),
                            ),
                          );
                        },
                        child: Text("ดูรายการและสั่งซื้อพวงหรีด"),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            "$label:",
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
          SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 14, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _infoList(String label, List<dynamic>? values) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
        ...?values?.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text("• $item", style: TextStyle(fontSize: 14, color: Colors.white70)),
            )),
      ],
    );
  }
}
