import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';


class AddAddressPage extends StatefulWidget {
  @override
  _AddAddressPageState createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController deceasedNameController = TextEditingController();
  final TextEditingController deceasedAgeController = TextEditingController();
  final TextEditingController ceremonyDateController = TextEditingController();
  final TextEditingController hostsController = TextEditingController();
  final TextEditingController dressCodeController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController watNameController = TextEditingController();

  bool isLoading = false;
  late Timer _debounce;

  LatLng selectedLocation = LatLng(13.736717, 100.523186); // Default: Bangkok
  MapController mapController = MapController();

  List<String> ceremonyScheduleList = [];
  List<String> ceremonyActivityList = [];
  List<TextEditingController> ceremonyActivityControllers = [];

  @override
  void initState() {
    super.initState();
    _debounce = Timer(const Duration(milliseconds: 0), () {});
  }

  @override
  void dispose() {
    _debounce.cancel();
    for (var controller in ceremonyActivityControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString('device_id');
    if (deviceId == null) {
      deviceId = Uuid().v4();
      await prefs.setString('device_id', deviceId);
    }
    return deviceId;
  }
/// รหัสจังหวัดจริง (กรมการปกครอง)
final Map<String, String> provinceCodes = {
  "กรุงเทพมหานคร": "10",
  "เชียงใหม่": "50",
  "เชียงราย": "57",
};

/// แมปอำเภอกรุงเทพฯ (เขต)
final Map<String, String> bangkokDistrictCodes = {
  "พระนคร": "01","ดุสิต": "02","หนองจอก": "03","บางรัก": "04","บางเขน": "05","บางกะปิ": "06",
  "ปทุมวัน": "07","ป้อมปราบศัตรูพ่าย": "08","พระโขนง": "09","มีนบุรี": "10","ลาดกระบัง": "11",
  "ยานนาวา": "12","สัมพันธวงศ์": "13","พญาไท": "14","ธนบุรี": "15","บางกอกใหญ่": "16","ห้วยขวาง": "17",
  "คลองสาน": "18","ตลิ่งชัน": "19","บางกอกน้อย": "20","บางขุนเทียน": "21","ภาษีเจริญ": "22",
  "หนองแขม": "23","ราษฎร์บูรณะ": "24","บางพลัด": "25","ดินแดง": "26","บึงกุ่ม": "27","สาทร": "28",
  "บางซื่อ": "29","จตุจักร": "30","บางคอแหลม": "31","ประเวศ": "32","คลองเตย": "33","สวนหลวง": "34",
  "จอมทอง": "35","ดอนเมือง": "36","ราชเทวี": "37","ลาดพร้าว": "38","วัฒนา": "39","บางแค": "40",
  "หลักสี่": "41","สายไหม": "42","คันนายาว": "43","สะพานสูง": "44","วังทองหลาง": "45","คลองสามวา": "46",
  "บางนา": "47","ทวีวัฒนา": "48","ทุ่งครุ": "49","บางบอน": "50",
};

/// แมปอำเภอเชียงใหม่
final Map<String, String> chiangMaiDistrictCodes = {
  "เมืองเชียงใหม่": "01","จอมทอง": "02","แม่แจ่ม": "03","เชียงดาว": "04","ดอยสะเก็ด": "05",
  "แม่แตง": "06","แม่ริม": "07","สะเมิง": "08","ฝาง": "09","แม่อาย": "10","พร้าว": "11",
  "สันป่าตอง": "12","สันกำแพง": "13","สันทราย": "14","หางดง": "15","ฮอด": "16","ดอยเต่า": "17",
  "อมก๋อย": "18","สารภี": "19","เวียงแหง": "20","ไชยปราการ": "21","แม่วาง": "22","แม่ออน": "23",
  "ดอยหล่อ": "24","กัลยาณิวัฒนา": "25",
};

/// แมปอำเภอเชียงราย
final Map<String, String> chiangRaiDistrictCodes = {
  "เมืองเชียงราย": "01","เวียงชัย": "02","เชียงของ": "03","เทิง": "04","พาน": "05",
  "ป่าแดด": "06","แม่จัน": "07","เชียงแสน": "08","แม่สาย": "09","แม่สรวย": "10","เวียงป่าเป้า": "11",
  "พญาเม็งราย": "12","เวียงแก่น": "13","ขุนตาล": "14","แม่ฟ้าหลวง": "15","แม่ลาว": "16",
  "เวียงเชียงรุ้ง": "17","ดอยหลวง": "18",
};
/// ฟังก์ชันช่วย normalize ชื่อ (ลบ "จ.", "อ.", "เมือง" และเว้นวรรครอบ ๆ)
String normalizeName(String name) {
  return name
      .replaceAll(RegExp(r'^(จ\.|อ\.)'), '') // ลบ จ. หรือ อ. ข้างหน้า
      .replaceAll('เมือง', '')               // ลบคำว่า "เมือง"
      .trim();
}
String getProvinceCode(String provinceName) {
  provinceName = normalizeName(provinceName);
  for (var entry in provinceCodes.entries) {
    if (provinceName.contains(normalizeName(entry.key))) return entry.value;
  }
  return '00';
}

String getDistrictCode(String provinceName, String districtName) {
  provinceName = normalizeName(provinceName);
  districtName = normalizeName(districtName);

  Map<String, String> districtMap = {};
  if (provinceName.contains(normalizeName("กรุงเทพมหานคร"))) districtMap = bangkokDistrictCodes;
  else if (provinceName.contains(normalizeName("เชียงใหม่"))) districtMap = chiangMaiDistrictCodes;
  else if (provinceName.contains(normalizeName("เชียงราย"))) districtMap = chiangRaiDistrictCodes;

  for (var entry in districtMap.entries) {
    if (districtName.contains(normalizeName(entry.key))) return entry.value;
  }
  return '00';
}



Future<String> generateJobCodeFromLatLng(double lat, double lng, {String? userLocation}) async {
  try {
    String province = '';
    String district = '';

    if (userLocation != null && userLocation.isNotEmpty) {
      // แยกจังหวัดกับอำเภอจาก user input
      List<String> parts = userLocation.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        province = normalizeName(parts[0]);
        district = normalizeName(parts[1]);
      } else if (parts.length == 1) {
        province = normalizeName(parts[0]);
      }
    } else {
      // ใช้ Placemark ตามเดิม
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) throw Exception("ไม่พบ placemark");

      province = normalizeName(placemarks.first.administrativeArea ?? '');
      district = normalizeName(
          placemarks.first.subAdministrativeArea ?? placemarks.first.locality ?? '');
    }

    String provinceCode = getProvinceCode(province);
    String districtCode = getDistrictCode(province, district);

    int randomCode = Random().nextInt(90) + 10;
    return '$provinceCode$districtCode$randomCode';
  } catch (e) {
    int fallback = Random().nextInt(900000) + 100000;
    return fallback.toString();
  }
}

Future<void> saveAddress() async {
  if (nameController.text.isEmpty ||
      locationController.text.isEmpty ||
      deceasedNameController.text.isEmpty ||
      ceremonyDateController.text.isEmpty ||
      hostsController.text.isEmpty ||
      dressCodeController.text.isEmpty ||
      contactController.text.isEmpty ||
      ceremonyScheduleList.isEmpty ||
      ceremonyActivityList.isEmpty ||
      watNameController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบ")),
    );
    return;
  }

  setState(() => isLoading = true);
  final deviceId = await getDeviceId();

  // 🔹 ประกาศฟังก์ชันช่วยเหลือภายใน saveAddress
  String safeText(String text) => text.isEmpty ? '-' : text;
  List<String> safeList(List<String> list) =>
      list.isEmpty ? ['-'] : list.map((e) => e.isEmpty ? '-' : e).toList();

  try {
    String jobId = Uuid().v4();
    String jobCode = await generateJobCodeFromLatLng(
    selectedLocation.latitude,
    selectedLocation.longitude,
    userLocation: locationController.text.trim()
);

    String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${selectedLocation.latitude},${selectedLocation.longitude}';

    await FirebaseFirestore.instance.collection('addresses').doc(jobId).set({
      'job_id': jobId,
      'job_code': jobCode,
      'device_id': deviceId,
      'name': safeText(nameController.text),
      'location': safeText(locationController.text),
      'latitude': selectedLocation.latitude,
      'longitude': selectedLocation.longitude,
      'google_maps_url': googleMapsUrl,
      'deceased_name': safeText(deceasedNameController.text),
      'deceased_age': safeText(deceasedAgeController.text),
      'ceremony_schedule': safeList(ceremonyScheduleList),
      'ceremony_activity': safeList(ceremonyActivityList),
      'hosts': safeText(hostsController.text),
      'dress_code': safeText(dressCodeController.text),
      'contact': safeText(contactController.text),
      'wat_name': safeText(watNameController.text),
      'created_at': DateTime.now().toIso8601String(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("บันทึกสำเร็จ รหัสงาน: $jobCode")),
    );
    Navigator.pop(context);
  } catch (e) {
    print("Error: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("เกิดข้อผิดพลาด")),
    );
  }

  setState(() => isLoading = false);
}

  Future<void> _selectTime(BuildContext context, int index) async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 9, minute: 0),
      initialEntryMode: TimePickerEntryMode.input,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selectedTime != null) {
      String formattedTime = _formatTimeWithSuffix(selectedTime);
      setState(() {
        ceremonyScheduleList[index] = formattedTime;
      });
    }
  }

  String _formatTimeWithSuffix(TimeOfDay time) {
    final DateTime now = DateTime.now();
    final DateTime parsedTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);

    final String formattedTime =
        "${parsedTime.hour.toString().padLeft(2, '0')}:${parsedTime.minute.toString().padLeft(2, '0')}";

    String suffix = '';
    if (parsedTime.hour == 12 && parsedTime.minute == 0) {
      suffix = 'เที่ยง';
    } else if (parsedTime.hour == 0) {
      suffix = 'เที่ยงคืน';
    } else if (parsedTime.hour >= 6 && parsedTime.hour < 12) {
      suffix = 'เช้า';
    } else if (parsedTime.hour >= 12 && parsedTime.hour < 16) {
      suffix = 'โมง';
    } else if (parsedTime.hour >= 16 && parsedTime.hour < 19) {
      suffix = 'เย็น';
    } else if (parsedTime.hour >= 19 && parsedTime.hour < 24) {
      suffix = 'ทุ่ม';
    }

    return '$formattedTime $suffix';
  }

  Widget buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text, String? hintText}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        ),
        onChanged: (value) {
          if (controller == locationController) {
            if (_debounce.isActive) _debounce.cancel();
            _debounce = Timer(const Duration(milliseconds: 800), () {
              searchLocation();
            });
          }
        },
      ),
    );
  }

  Future<void> searchLocation() async {
    String address = locationController.text.trim();
    if (address.isEmpty) return;

    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        setState(() {
          selectedLocation = LatLng(locations.first.latitude, locations.first.longitude);
        });
        mapController.move(selectedLocation, 12.0);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("ไม่พบที่อยู่ที่ระบุ")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("ไม่พบที่อยู่ที่ระบุ")));
    }
  }

  Widget _buildMap() {
    LatLngBounds thailandBounds = LatLngBounds(
      LatLng(5.5, 97.0),
      LatLng(20.5, 105.5),
    );

    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent),
      ),
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          center: selectedLocation,
          zoom: 6.0,
          minZoom: 6.0,
          maxZoom: 12.0,
          bounds: thailandBounds,
          boundsOptions: FitBoundsOptions(padding: EdgeInsets.all(8)),
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: selectedLocation,
                width: 48,
                height: 48,
                child: Icon(Icons.location_on, color: Colors.red, size: 48),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDateField(BuildContext context, String label, TextEditingController controller) {
    return InkWell(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );
        if (pickedDate != null) {
          controller.text = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
        }
      },
      child: IgnorePointer(
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget buildSection(String title, List<Widget> children) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text("เพิ่มข้อมูลสถานที่จัดพิธีฌาปนกิจ", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            buildSection("ข้อมูลสถานที่", [
              buildTextField("ชื่อที่อยู่งาน", nameController),
              buildTextField("สถานที่", locationController, hintText: "กรุณากรอกที่อยู่ เช่น 'สยามสแควร์ กรุงเทพฯ'"),
              SizedBox(height: 10),
              _buildMap(),
            ]),
            buildSection("ข้อมูลผู้วายชนม์", [
              buildTextField("ชื่อผู้วายชนม์", deceasedNameController),
              buildTextField("อายุผู้วายชนม์", deceasedAgeController, keyboardType: TextInputType.number),
            ]),
            buildSection("รายละเอียดงานศพ", [
              buildDateField(context, "วันที่จัดพิธี", ceremonyDateController),
              buildTextField("รายชื่อเจ้าภาพ", hostsController),
              buildTextField("การแต่งกาย", dressCodeController),
              buildTextField("ติดต่อเพิ่มเติม", contactController, keyboardType: TextInputType.number),
              buildTextField("ชื่อศาลา/วัด", watNameController),
            ]),
            buildSection("กำหนดการพิธี", [
              ...ceremonyScheduleList.asMap().entries.map((entry) {
                int index = entry.key;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectTime(context, index),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: TextEditingController(text: ceremonyScheduleList[index]),
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: "กำหนดเวลากิจกรรม ${index + 1}",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                  filled: true,
                                  fillColor: Colors.grey[100],
                                  labelStyle: TextStyle(color: Colors.black),
                                ),
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: ceremonyActivityControllers[index],
                            onChanged: (value) {
                              setState(() {
                                ceremonyActivityList[index] = value;
                              });
                            },
                            decoration: InputDecoration(
                              labelText: "กิจกรรม",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                              filled: true,
                              fillColor: Colors.grey[100],
                              labelStyle: TextStyle(color: Colors.black),
                            ),
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.black54),
                          onPressed: () {
                            setState(() {
                              ceremonyScheduleList.removeAt(index);
                              ceremonyActivityList.removeAt(index);
                              ceremonyActivityControllers[index].dispose();
                              ceremonyActivityControllers.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    ceremonyScheduleList.add('');
                    ceremonyActivityList.add('');
                    ceremonyActivityControllers.add(TextEditingController());
                  });
                },
                icon: Icon(Icons.add, color: Colors.white),
                label: Text("เพิ่มเวลากิจกรรม"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ]),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: saveAddress,
                    child: Text("บันทึกข้อมูล"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
