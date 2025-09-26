import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/funeral_list/wreath_list_page.dart';
import 'package:test/Order/backgrouds.dart';
import 'package:test/src/OrderPage.dart';
import 'package:google_fonts/google_fonts.dart';

class FuneralListPage extends StatefulWidget {
  final String jobId;
  // final String jobcode;
  
  final String addressId;

  FuneralListPage({
    super.key,
    this.jobId = '',
    // this.jobcode = '',
    
    required this.addressId,
  });

  @override
  FuneralListPageState createState() => FuneralListPageState();
}

class FuneralListPageState extends State<FuneralListPage> {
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
  void didUpdateWidget(covariant FuneralListPage oldWidget) {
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
      title: Text(
        "รายการที่อยู่งาน",
        style: TextStyle(color: Colors.white),
      ),
      iconTheme: IconThemeData(color: Colors.white),
      leading: IconButton(
        icon: Icon(Icons.arrow_back),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    ),
    body: Container(
      padding: EdgeInsets.all(10),
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(height: 10),

          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'ค้นหาสถานที่/รหัสอ้างอิง',
                prefixIcon: Icon(Icons.search, color: Colors.black87),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: _updateSearchQuery,
              maxLength: 6, // ถ้าต้องการจำกัดตัวเลข 13 หลัก
              keyboardType: TextInputType.number,
            ),
          ),

          // List of addresses
          Expanded(
            child: _searchQuery.length == 6
                ? StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection('addresses')
                        .where('job_code', isEqualTo: _searchQuery)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
                      }
                      if (!snapshot.hasData) {
                        return Center(child: CircularProgressIndicator());
                      }

                      var addressesFromFirestore = snapshot.data!.docs;

                      if (addressesFromFirestore.isEmpty) {
                        return Center(
                          child: Text(
                            'ไม่พบข้อมูลที่ค้นหา',
                            style: GoogleFonts.prompt(),
                          ),
                        );
                      }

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
                                "รหัสอ้างอิง: ${address['job_code'] ?? 'ไม่ระบุ'}",
                                style: GoogleFonts.prompt(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              subtitle: Text(
                                "ชื่อผู้วายชนม์: ${address['deceased_name'] ?? 'ไม่ระบุ'}",
                                style: GoogleFonts.prompt(fontSize: 13),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => WreathListPage(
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
                  )
                : Center(
                    child: Text(
                      'กรุณาใส่รหัสอ้างอิงให้ครบ 6 หลัก',
                      style: GoogleFonts.prompt(fontSize: 16),
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}
}