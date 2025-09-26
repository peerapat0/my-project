import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'add_address_page.dart';
import 'package:test/host/list.dart';
import 'package:test/host/editAddressPage.dart';
import 'package:flutter/rendering.dart';
import 'package:test/src/role_selection_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';

class AddressListPage extends StatefulWidget {
  final String jobId;

  AddressListPage({Key? key, required this.jobId}) : super(key: key);

  @override
  _AddressListPageState createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('device_id');

    if (deviceId == null) {
      deviceId = Uuid().v4();
      await prefs.setString('device_id', deviceId);
    }

    return deviceId;
  }

  String _generateGoogleMapsUrl(String location) {
    if (location.isEmpty) {
      return "https://www.google.com/maps/search/?api=1&query=0,0";
    }
    return "https://www.google.com/maps/search/?api=1&query=$location";
  }

  Future<void> _saveQrCode(GlobalKey globalKey, String qrData, String addressId) async {
    try {
      RenderRepaintBoundary boundary = globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/qr_address_$addressId.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("บันทึกรูป QR ที่ $filePath")),
      );
    } catch (e) {
      print("เกิดข้อผิดพลาด: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => RoleSelectionPage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: const ui.Color.fromARGB(255, 255, 255, 255),
        appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: Colors.white),
          title: Text(
            "โปรดระบุข้อมูลสถานที่จัดพิธีฌาปนกิจ",
            style: GoogleFonts.prompt(fontSize: 20, color: Colors.white),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton.icon(
              icon: Icon(Icons.add, color: const ui.Color.fromARGB(255, 255, 255, 255)),
              label: Text("โปรดสร้างที่อยู่งาน", style: TextStyle(color: const ui.Color.fromARGB(255, 255, 255, 255))),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
                backgroundColor: const ui.Color.fromARGB(255, 0, 0, 0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddAddressPage()),
                );
              },
            ),
          ),
        ),
        body: FutureBuilder<String>(
          future: getDeviceId(),
          builder: (context, snapshotDeviceId) {
            if (!snapshotDeviceId.hasData) {
              return Center(child: CircularProgressIndicator(color: Colors.white));
            }

            final deviceId = snapshotDeviceId.data!;

            return StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('addresses')
                  .where('device_id', isEqualTo: deviceId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator(color: Colors.white));
                }

                var addresses = snapshot.data!.docs;

                if (addresses.isEmpty) {
                  return Center(
                    child: Text("ยังไม่มีข้อมูล",
                        style: GoogleFonts.prompt(color: Colors.white)),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: addresses.length,
                  itemBuilder: (context, index) {
                    var address = addresses[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddressDetailPage1(
                              address: address,
                              generateUrl: _generateGoogleMapsUrl,
                              saveQrCode: _saveQrCode,
                            ),
                          ),
                        );
                      },
                      child: Card(
                        color: Colors.grey[900],
                        margin: EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                address['name'] ?? "ไม่ระบุชื่อสถานที่",
                                style: GoogleFonts.prompt(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "ผู้วายชนม์: ${address['deceased_name'] ?? "ไม่ระบุ"}",
                                style: GoogleFonts.prompt(fontSize: 16, color: Colors.white70),
                              ),
                              SizedBox(height: 8),
                              // Text(
                              //   "รหัสอ้างอิง: ${address['job_id'] ?? 'ไม่ระบุ'}",
                              //   style: GoogleFonts.prompt(fontSize: 14, color: Colors.white54),
                              // ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class AddressDetailPage1 extends StatelessWidget {
  final DocumentSnapshot address;
  final String Function(String) generateUrl;
  final Future<void> Function(GlobalKey, String, String) saveQrCode;

  AddressDetailPage1({
    required this.address,
    required this.generateUrl,
    required this.saveQrCode,
  });

String _generateDeepLink(String jobId) {
  return 'wreathapp://address?job_id=$jobId';
}



  @override
  Widget build(BuildContext context) {
    String location = address['location'] ?? '';
    String googleMapsUrl = generateUrl(location);
    String deepLinkUrl = _generateDeepLink(address.id);

    GlobalKey qrKeyMaps = GlobalKey();
    GlobalKey qrKeyDeepLink = GlobalKey();

    return Scaffold(
      backgroundColor: const ui.Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("รายละเอียดงาน", style: GoogleFonts.prompt(color: Colors.white)),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: const ui.Color.fromARGB(255, 255, 255, 255)),
                onPressed: () => _editAddress(context, address),
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red[400]),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: Colors.white,
                      title: Text("ยืนยันการลบ", style: TextStyle(color: Colors.black)),
                      content: Text("คุณแน่ใจหรือไม่ว่าต้องการลบรายการนี้?", style: TextStyle(color: Colors.black)),
                      actions: [
                        TextButton(
                          child: Text("ยกเลิก", style: TextStyle(color: Colors.black)),
                          onPressed: () => Navigator.pop(context),
                        ),
                        TextButton(
                          child: Text("ลบ", style: TextStyle(color: Colors.red)),
                          onPressed: () {
                            _deleteAddress(address.id);
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("📍 ข้อมูลสถานที่"),
            _infoRow("ชื่อสถานที่", address['name']),
            _infoRow("สถานที่", location),

            SizedBox(height: 10),
            _sectionTitle("🕊 ข้อมูลผู้วายชนม์"),
            _infoRow("ชื่อ", address['deceased_name']),
            _infoRow("อายุ", "${address['deceased_age']} ปี"),

            SizedBox(height: 10),
            _sectionTitle("📅 กำหนดการพิธี"),
            _infoList("กำหนดการ", address['ceremony_schedule']),
            _infoList("กิจกรรมพิธี", address['ceremony_activity']),

            SizedBox(height: 10),
            _sectionTitle("👥 เจ้าภาพงาน"),
            _infoRow("เจ้าภาพ", address['hosts']),
            _infoRow("การแต่งกาย", address['dress_code']),
            _infoRow("เบอร์โทร", address['contact']),
            _infoRow("วันที่", (address.data() as Map<String, dynamic>)['date'] ?? 'ไม่มีข้อมูล'),
            _infoRow("ศาลาที่", address['wat_name'] ?? "ไม่ระบุ"),

            SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text("QR Code สถานที่จัดงาน (Google Maps)", style: GoogleFonts.prompt(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                  SizedBox(height: 10),
                  RepaintBoundary(
                    key: qrKeyMaps,
                    child: QrImageView(
                      data: googleMapsUrl,
                      version: QrVersions.auto,
                      size: 150.0,
                    ),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: Icon(Icons.download, color: Colors.white),
                    label: Text("บันทึก QR Code Google Maps", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: () => saveQrCode(qrKeyMaps, googleMapsUrl, address.id),
                  ),

                  SizedBox(height: 40),

                  Text("QR Code สั่งซื้อพวงหรีด (โหลดแอพก่อนนำไปใช้)", style: GoogleFonts.prompt(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                  SizedBox(height: 10),
                  RepaintBoundary(
                    key: qrKeyDeepLink,
                    child: QrImageView(
                      data: deepLinkUrl,
                      version: QrVersions.auto,
                      size: 150.0,
                    ),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: Icon(Icons.download, color: Colors.white),
                    label: Text("บันทึก QR Code ", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: () => saveQrCode(qrKeyDeepLink, deepLinkUrl, "${address.id}_deeplink"),
                  ),

                  SizedBox(height: 20),

                  ElevatedButton.icon(
                    icon: Icon(Icons.image, color: Colors.white),
                    label: Text("ดูรายการรูป", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListImagesPage(
                            jobId: "",
                            addressId: address.id,
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          title,
          style: GoogleFonts.prompt(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      );

  Widget _infoRow(String label, String? value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text("$label:", style: GoogleFonts.prompt(fontSize: 14, color: Colors.grey[800])),
            SizedBox(width: 8),
            Expanded(child: Text(value ?? "ไม่ระบุ", style: GoogleFonts.prompt(fontSize: 14, color: Colors.black))),
          ],
        ),
      );

  Widget _infoList(String label, List<dynamic>? values) {
    if (values == null || values.isEmpty) {
      return _infoRow(label, "ไม่ระบุ");
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label:", style: GoogleFonts.prompt(fontSize: 14, color: Colors.grey[800])),
        ...values.map((v) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Text("• $v", style: GoogleFonts.prompt(fontSize: 14, color: Colors.black)),
            )),
      ],
    );
  }

  void _deleteAddress(String docId) {
    FirebaseFirestore.instance.collection('addresses').doc(docId).delete();
  }

  void _editAddress(BuildContext context, DocumentSnapshot addressFirestore) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAddressPage(editAddress: addressFirestore),
      ),
    );
  }
}
