import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:test/search/SearchPage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:test/Order/review_page.dart';
import 'package:test/Order/WaitingForApprovalPage%20.dart';
import 'package:test/search/add_wreath_image_page.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;



// หน้าเลือกพื้นหลัง (พวงหรีด)


class WreathSelectionPage extends StatefulWidget {
   final String addressId; // ชนิดข้อมูลต้องเป็น String
   final String jobId;
   final String paymentId;
  const WreathSelectionPage({super.key,required this.jobId, required this.addressId,required this.paymentId,});

  @override
  _WreathSelectionPageState createState() => _WreathSelectionPageState();
}

class _WreathSelectionPageState extends State<WreathSelectionPage> with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _wreaths = [];
  List<Map<String, dynamic>> _flowers = [];
  String? selectedWreathImagePath;
  int? selectedWreathPrice;
  String? selectedFlowerImagePath;
  int? selectedFlowerPrice;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadWreaths();
    _loadFlowers();
  }
  Future<String?> _getImageUrlFromStorage(String folder, String name) async {
  List<String> extensions = ['jpg', 'jpeg', 'png'];
  for (String ext in extensions) {
    try {
      String url = await FirebaseStorage.instance
          .ref('$folder/$name.$ext')
          .getDownloadURL();
      return url; // ถ้าเจอ ให้ return ทันที
    } catch (e) {
      // print("ไม่พบ: $folder/$name.$ext");
    }
  }
  return null; // ถ้าไม่เจอเลย
}

Future<void> _loadWreaths() async {
  QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('wreaths').get();
  List<Map<String, dynamic>> dataList = [];
  for (var doc in snapshot.docs) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String name = data['name'];
    int price = (data['price'] as num).toInt();
    String? imagePath = data['image_url']; // ✅ ใช้ image_url แทน

    if (imagePath != null && imagePath.isNotEmpty) {
      dataList.add({'name': name, 'price': price, 'imagePath': imagePath});
    } else {
      print("ไม่พบ URL ของ $name");
    }
  }
  if (!mounted) return;
  setState(() => _wreaths = dataList);
}


Future<void> _loadFlowers() async {
  QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('flower').get();
  List<Map<String, dynamic>> dataList = [];
  for (var doc in snapshot.docs) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String name = data['name'];
    int price = (data['price'] as num).toInt();
    String? imagePath = data['image_url']; // ✅ ดึงจาก field image_url โดยตรง

    if (imagePath != null && imagePath.isNotEmpty) {
      dataList.add({'name': name, 'price': price, 'imagePath': imagePath});
    } else {
      print("ไม่พบ URL ของ $name");
    }
  }
  if (!mounted) return;
  setState(() => _flowers = dataList);
}


  void _selectWreath(String imagePath, int price) {
    setState(() {
      selectedWreathImagePath = imagePath;
      selectedWreathPrice = price;
    });
  }

  void _selectFlower(String imagePath, int price) {
    setState(() {
      selectedFlowerImagePath = imagePath;
      selectedFlowerPrice = price;
    });
  }

 @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      title: const Text(
        "เลือกพวงหรีดและดอกไม้",
        style: TextStyle(color: Colors.black),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: Colors.black,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey,
        tabs: const [
          Tab(text: "เลือกพื้นหลัง"),
          Tab(text: "เลือกดอกไม้"),
        ],
      ),
    ),
    body: Column(
      children: [
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildGrid(_wreaths, _selectWreath),
              _buildGrid(_flowers, _selectFlower),
            ],
          ),
        ),
        if (selectedWreathImagePath != null || selectedFlowerImagePath != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selectedWreathImagePath != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.network(
                        selectedWreathImagePath!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  if (selectedFlowerImagePath != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.network(
                        selectedFlowerImagePath!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (selectedWreathImagePath != null && selectedFlowerImagePath != null)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (widget.addressId.isEmpty) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddressListPagesearch(
                        jobId: widget.jobId,
                        addressId: '',
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EnterTextPage(
                        backgroundImagePath: selectedWreathImagePath,
                        flowerImagePath: selectedFlowerImagePath,
                        backgroundImagePrice: selectedWreathPrice?.toDouble() ?? 0.0,
                        flowerImagePrice: selectedFlowerPrice?.toDouble() ?? 0.0,
                        addressId: widget.addressId,
                        jobId: widget.jobId,
                        paymentId: widget.paymentId,
                      ),
                    ),
                  );
                }
              },
              child: const Text("ดำเนินการต่อ"),
            ),
          ),
      ],
    ),
  );
}

Widget _buildGrid(List<Map<String, dynamic>> items, Function(String, int) onTap) {
  if (items.isEmpty) {
    return const Center(child: CircularProgressIndicator());
  }

  return GridView.builder(
    padding: const EdgeInsets.all(12),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      childAspectRatio: 0.75,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      final isSelected = (item['imagePath'] == selectedWreathImagePath || item['imagePath'] == selectedFlowerImagePath);

      return GestureDetector(
        onTap: () => onTap(item['imagePath'], item['price']),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? Colors.grey[100] : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.black : Colors.grey.shade300,
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  item['imagePath'],
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 80),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  children: [
                    Text(
                      item['name'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "ราคา ${item['price']} บาท",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
}

class EnterTextPage extends StatefulWidget {
  final String? backgroundImagePath;
  final String? flowerImagePath;
  final double backgroundImagePrice;
  final double flowerImagePrice;
  final String addressId;
  final String jobId;
  final String paymentId;
  const EnterTextPage({
    super.key,
    this.backgroundImagePath,
    this.flowerImagePath,
    required this.backgroundImagePrice,
    required this.flowerImagePrice,
    required this.addressId,
     required this.jobId,
     required this.paymentId,
  });

  @override
  _EnterTextPageState createState() => _EnterTextPageState();
}

class _EnterTextPageState extends State<EnterTextPage> {
  final TextEditingController _line1Controller = TextEditingController();
  final TextEditingController _line2Controller = TextEditingController();
  
  String selectedFont = 'Kanit'; // ฟอนต์เริ่มต้นที่เลือก
  List<String> fonts = []; // ตัวแปรเก็บฟอนต์จาก Firebase

  @override
  void initState() {
    super.initState();
    // ดึงฟอนต์จาก Firebase
    _loadFontsFromFirebase();
  }

  // ฟังก์ชันสำหรับดึงข้อมูลฟอนต์จาก Firestore
  Future<void> _loadFontsFromFirebase() async {
    FirebaseFirestore.instance
        .collection('selected_fonts') // คอลเล็กชันใน Firestore ที่เก็บฟอนต์
        .get()
        .then((querySnapshot) {
      List<String> fontList = [];
      querySnapshot.docs.forEach((doc) {
        fontList.add(doc['fontName']); // สมมติว่า 'font_name' เป็นฟิลด์ใน Firestore
      });

      setState(() {
        fonts = fontList;
        if (fonts.isNotEmpty && !fonts.contains(selectedFont)) {
          selectedFont = fonts.first; // เลือกฟอนต์แรกหากฟอนต์เริ่มต้นไม่ได้อยู่ในรายการ
        }
      });
    }).catchError((error) {
      print('Error loading fonts: $error');
    });
  }

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('images/02.png'), // สามารถปรับเป็นภาพสีขาวดำ
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "กรอกข้อความของคุณ",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "เลือกรูปแบบตัวหนังสือ",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                 fonts.isEmpty
              ? const CircularProgressIndicator()
              : DropdownButton<String>(
                  value: selectedFont,
                  items: fonts.map((font) {
                    return DropdownMenuItem<String>(
                      value: font,
                      child: Text(
                        font,
                        style: TextStyle(
                          fontFamily: font,
                          fontSize: 20,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedFont = value!;
                    });
                  },
                ),

                  const SizedBox(height: 15),
                  _buildTextInput("ข้อความ", _line2Controller),
                  const SizedBox(height: 15),
                  _buildTextInput("จาก", _line1Controller),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CombineImagesPage(
                            backgroundImagePath: widget.backgroundImagePath,
                            flowerImagePath: widget.flowerImagePath,
                            line1Text: _line1Controller.text,
                            line2Text: _line2Controller.text,
                            backgroundImagePrice: widget.backgroundImagePrice,
                            flowerImagePrice: widget.flowerImagePrice,
                            selectedFont: selectedFont,
                            addressId: widget.addressId,
                            jobId: widget.jobId,
                            paymentId: widget.paymentId,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black, // ปรับปุ่มเป็นสีดำ
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      "บันทึกข้อความ",
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInput(String label, TextEditingController controller) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontFamily: selectedFont,
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 5),
      SizedBox(
        width: 280,
        height: 45,
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: selectedFont,
            color: Colors.black,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: "กรอกข้อความ",
            hintStyle: TextStyle(
              fontFamily: selectedFont,
              color: Colors.black54,
              fontSize: 14,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ],
  );
}
}
// หน้าที่รวมภาพพื้นหลังและดอกไม้
class CombineImagesPage extends StatefulWidget {
  final String? backgroundImagePath;
  final String? flowerImagePath;
  final String? line1Text;
  final String? line2Text;
  final double backgroundImagePrice; // เพิ่มราคา background image
  final double flowerImagePrice; // เพิ่มราคา flower image
  final String selectedFont;
  final String addressId; 
  final String jobId;
  final String paymentId;
  
  const CombineImagesPage({
    super.key,
    this.backgroundImagePath,
    this.flowerImagePath,
    this.line1Text,
    this.line2Text,
    required this.backgroundImagePrice, 
    required this.flowerImagePrice, 
    required this.selectedFont,
    required this.addressId,
    required this.jobId,
    required this.paymentId,
  });

  @override
  _CombineImagesPageState createState() => _CombineImagesPageState();
}

class _CombineImagesPageState extends State<CombineImagesPage> {
  Uint8List? combinedImageBytes;
  ui.Image? combinedImage;
  bool _isButtonPressed = false;
  bool isImageCombined = false;
  bool isPaid = false;
  bool isDownloaded = false;
  bool _isCombining = false;
  bool _isLoading = false;
  
  double get totalPrice => widget.backgroundImagePrice + widget.flowerImagePrice; // Calculate the total price

  void _handlePaymentSuccess() {
    setState(() {
      isPaid = true; // Update status after successful payment
    });
  }

  /// ✅ reset state ก่อน combine ใหม่ทุกครั้ง
  void _resetState() {
    setState(() {
      combinedImageBytes = null;
      combinedImage = null;
      isImageCombined = false;
      _isButtonPressed = false;
      _isLoading = false;
      _isCombining = false;
    });
  }

  void _combineImages() async {
    if (widget.backgroundImagePath == null || widget.flowerImagePath == null) {
      print("Error: Missing image paths.");
      return;
    }

    _resetState(); // ✅ reset ก่อน combine ใหม่

    setState(() {
      _isButtonPressed = true;
      _isLoading = true; 
    });

    try {
      // Load images (background and flower)
      Uint8List backgroundBytes;
      Uint8List flowerBytes;

      if (widget.backgroundImagePath!.startsWith('http')) {
        final response = await http.get(Uri.parse(widget.backgroundImagePath!));
        if (response.statusCode == 200) {
          backgroundBytes = response.bodyBytes;
        } else {
          print("❌ Failed to load background image from URL.");
          return;
        }
      } else {
        backgroundBytes = await File(widget.backgroundImagePath!).readAsBytes();
      }

      if (widget.flowerImagePath!.startsWith('http')) {
        final response = await http.get(Uri.parse(widget.flowerImagePath!));
        if (response.statusCode == 200) {
          flowerBytes = response.bodyBytes;
        } else {
          print("❌ Failed to load flower image from URL.");
          return;
        }
      } else {
        flowerBytes = await File(widget.flowerImagePath!).readAsBytes();
      }

      final backgroundImage = await _loadImageFromBytes(backgroundBytes);
      final flowerImage = await _loadImageFromBytes(flowerBytes);

      if (backgroundImage == null || flowerImage == null) {
        print("Error: One or both images failed to load.");
        return;
      }

      int width = backgroundImage.width;
      int height = backgroundImage.height;

      final resizedBackgroundImage = await _resizeImage(
        backgroundImage,
        width: width.toDouble(),
        height: height.toDouble(),
      );

      double flowerScale = 1;
      double flowerWidth = width * flowerScale;
      double flowerHeight = (flowerWidth / flowerImage.width) * flowerImage.height;

      final resizedFlowerImage = await _resizeImage(
        flowerImage,
        width: flowerWidth,
        height: flowerHeight,
      );

      final pictureRecorder = ui.PictureRecorder();
      final canvas = Canvas(
        pictureRecorder,
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      );

      // วาดพื้นหลัง
      canvas.drawImage(resizedBackgroundImage, Offset.zero, Paint());

      // วาดดอกไม้ตรงกลาง
      final flowerTargetRect = Rect.fromLTWH(
        (width / 2) - (flowerWidth / 2),
        (height / 2) - (flowerHeight / 2),
        flowerWidth,
        flowerHeight,
      );

      final flowerSourceRect = Rect.fromLTWH(
        0,
        0,
        resizedFlowerImage.width.toDouble(),
        resizedFlowerImage.height.toDouble(),
      );

      canvas.drawImageRect(
        resizedFlowerImage,
        flowerSourceRect,
        flowerTargetRect,
        Paint(),
      );

      // วาดข้อความ
      final textStyle1 = GoogleFonts.getFont(
        widget.selectedFont,
        fontSize: 33,
        fontWeight: FontWeight.bold,
        color: const Color.fromARGB(255, 0, 0, 0),
      );

      final textStyle2 = GoogleFonts.getFont(
        widget.selectedFont,
        fontSize: 35,
        fontWeight: FontWeight.bold,
        color: const Color.fromARGB(255, 0, 0, 0),
      );

      final textPainter1 = TextPainter(
        text: TextSpan(text: widget.line1Text ?? "", style: textStyle1),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );

      final textPainter2 = TextPainter(
        text: TextSpan(text: widget.line2Text ?? "", style: textStyle2),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );

      textPainter1.layout();
      textPainter2.layout();

      double centerX1 = (width / 2) - (textPainter1.width / 2);
      double centerX2 = (width / 2) - (textPainter2.width / 2);

      double centerY = height * 0.5;
      double lineSpacing = (textPainter1.height + textPainter2.height) * -1.18;
      double textY1 = centerY - (textPainter1.height + lineSpacing / 2);
      double textY2 = centerY + (textPainter2.height / 2) + (lineSpacing / 2);

      textPainter1.paint(canvas, Offset(centerX1, textY1));
      textPainter2.paint(canvas, Offset(centerX2, textY2));

      final picture = pictureRecorder.endRecording();
      final img = await picture.toImage(width, height);

      // Save the combined image as a file
      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/combined_image_${DateTime.now().millisecondsSinceEpoch}.png';
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final uint8List = byteData!.buffer.asUint8List();
      await File(filePath).writeAsBytes(uint8List);

      setState(() {
        combinedImageBytes = uint8List;
        combinedImage = img;
        isImageCombined = true;
        _isButtonPressed = false;
        _isLoading = false; 
      });
    } catch (e) {
      print("❌ Error combining images: $e");
    }
  }

  Future<ui.Image> _resizeImage(ui.Image image, {required double width, required double height}) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));
    final paint = Paint();

    final srcRect = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dstRect = Rect.fromLTWH(0, 0, width, height);

    canvas.drawImageRect(image, srcRect, dstRect, paint);

    final picture = recorder.endRecording();
    return picture.toImage(width.toInt(), height.toInt());
  }

  Future<ui.Image> _loadImageFromBytes(Uint8List bytes) async {
    return decodeImageFromList(bytes);
  }

@override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async {
      return !(isPaid || isDownloaded); // ถ้าไม่ชำระและไม่ดาวน์โหลด ถึงจะย้อนกลับไม่ได้
    },
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "ตัวอย่างรูปพวงหรีด",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!isImageCombined)
                ElevatedButton(
                  onPressed: _isButtonPressed || _isLoading ? null : _combineImages,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text(
                    "ถัดไป",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              const SizedBox(height: 30),
              // ตัวหมุนจะแสดงเมื่อเริ่มรวมภาพ
              if (_isLoading)
                const CircularProgressIndicator(), // แสดงตัวหมุนเมื่อรวมภาพ
              if (combinedImage != null && isImageCombined)
                Column(
                  children: [
                    // แสดงภาพเมื่อรวมเสร็จแล้ว
                    FutureBuilder<Uint8List>( 
                      future: _convertImageToBytes(combinedImage!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          // ตัวหมุนจะแสดงเมื่อโหลดภาพ
                          return const CircularProgressIndicator(); 
                        } else if (snapshot.hasError) {
                          return const Text("❌ โหลดภาพไม่สำเร็จ", style: TextStyle(color: Colors.black));
                        } else if (snapshot.hasData) {
                          // แสดงภาพหลังจากโหลดเสร็จ
                          return Center(
                            child: Container(
                              width: 300,
                              height: 300,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(
                                  snapshot.data!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        } else {
                          return const Text("❌ ไม่สามารถแสดงภาพได้", style: TextStyle(color: Colors.black));
                        }
                      },
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentPage(
                              totalPrice: totalPrice,
                              jobId: widget.jobId,
                              combinedImageBytes: combinedImageBytes!,
                              line1Text: widget.line1Text ?? '',
                              line2Text: widget.line2Text ?? '',
                              addressId: widget.addressId,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(200, 50),
                      ),
                      child: const Text("ชำระเงิน"),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<Uint8List> _convertImageToBytes(ui.Image image) async {
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}


}
class PaymentPage extends StatefulWidget {
  final double totalPrice;
  final String? line1Text;
  final String? line2Text;
  final String addressId;
  final String jobId;
  final Uint8List combinedImageBytes;

  const PaymentPage({
    super.key, 
    required this.totalPrice,
    required this.line1Text,
    required this.line2Text,
    required this.addressId, 
    required this.jobId,   
    required this.combinedImageBytes,  
  });

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  File? _paymentSlip;
  String? _paymentSlipFileName;
  bool _isLoading = false; // ตัวแปรโหลด

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      await _savePaymentSlip(imageFile);
    }
  }

  Future<void> _savePaymentSlip(File imageFile) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.uri.pathSegments.last}';
      final storageRef = FirebaseStorage.instance.ref().child('payment_slips/$fileName');

      final uploadTask = storageRef.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        _paymentSlip = imageFile;
        _paymentSlipFileName = downloadUrl;
      });

      print('✅ สลิปถูกอัปโหลดไปที่ Firebase Storage: $downloadUrl');
    } catch (e) {
      print('❌ อัปโหลดสลิปล้มเหลว: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาดในการอัปโหลดสลิป")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _savePayment() async {
    if (_paymentSlip == null || _paymentSlipFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณาอัปโหลดสลิปการโอนเงิน")),
      );
      return;
    }

    try {
      final paymentRef = await _firestore.collection('payments').add({
        'totalPrice': widget.totalPrice,
        'paymentSlipUrl': _paymentSlipFileName,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final paymentId = paymentRef.id;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ข้อมูลการชำระเงินถูกบันทึกแล้ว")),
      );

      _handlePaymentSuccess(paymentId);
    } catch (e) {
      print("❌ เกิดข้อผิดพลาดในการบันทึกข้อมูล: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาดในการบันทึกข้อมูล")),
      );
    }
  }

  void _handlePaymentSuccess(String paymentId) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => WaitingForApprovalPage(
          addressId: widget.addressId,
          jobId: widget.jobId,
          paymentId: paymentId,
          line1Text: widget.line1Text ?? '',
          line2Text: widget.line2Text ?? '',
          combinedImageBytes: widget.combinedImageBytes,
        ),
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      title: const Text(
        "โปรดชำระเงิน",
        style: TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
      ),
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      iconTheme: const IconThemeData(color: Color.fromARGB(255, 255, 254, 254)),
      elevation: 0.5,
    ),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "จำนวนเงินที่ต้องจ่าย",
              style: TextStyle(fontSize: 18, color: Colors.grey[800]),
            ),
            const SizedBox(height: 8),
            Text(
              "${widget.totalPrice.toStringAsFixed(2)} บาท",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 24),
          Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    const Text(
                      "บัญชีธนาคารกรุงไทย\nชื่อบัญชี: นายพีรภัทร บริสุทธิ์\nเลขที่บัญชี: 546-041-6620",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: '546-041-6620'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('คัดลอกเลขที่บัญชีแล้ว')),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text("คัดลอกเลขที่บัญชี"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey[50],
                        foregroundColor: Colors.black87,
                        elevation: 1,
                        minimumSize: const Size(180, 40),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // แสดงภาพสลิปหรือไอคอน + loading
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _paymentSlip != null
                        ? Image.file(
                            _paymentSlip!,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image, size: 80, color: Colors.grey),
                  ),
                ),
                if (_isLoading)
                  const CircularProgressIndicator(),
              ],
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.upload_file, color: Colors.black),
              label: const Text("อัปโหลดสลิปการโอนเงิน", style: TextStyle(color: Colors.black)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 2,
                side: const BorderSide(color: Colors.black),
                minimumSize: const Size(200, 50),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _savePayment,
              icon: const Icon(Icons.check_circle, color: Colors.white),
              label: const Text("ยืนยันการชำระเงิน", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(200, 50),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}