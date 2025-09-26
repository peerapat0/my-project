import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/host/address_list_page.dart';
import 'package:test/Order/backgrouds.dart';
import 'dart:async';

import 'dart:math';

class ListImagesPage extends StatefulWidget {
  final String addressId;
  final String jobId;

  const ListImagesPage({
    super.key,
    required this.jobId,
    required this.addressId,
  });

  @override
  _ListImagesPageState createState() => _ListImagesPageState();
}

class _ListImagesPageState extends State<ListImagesPage> {
  late FirebaseFirestore _firestore;
  List<Map<String, dynamic>> _imagesFromFirebase = [];
  bool _isLoading = true;
  bool _isSlideshowPlaying = false;
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
    _pageController = PageController(initialPage: _currentPage);
    _fetchDataFromFirebase();
  }

  Future<void> _fetchDataFromFirebase() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('image_texts')
          .where('addressId', isEqualTo: widget.addressId)
          .get();

      setState(() {
        _imagesFromFirebase = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          String imageUrl = data['combinedImage'] ?? '';
          if (imageUrl.isNotEmpty) {
            data['imageUrl'] = imageUrl;
          }
          return data;
        }).toList();
      });
    } catch (e) {
      print('❌ Error fetching images from Firebase: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startSlideshow() {
    setState(() {
      _isSlideshowPlaying = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentPage < _imagesFromFirebase.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  void _stopSlideshow() {
    setState(() {
      _isSlideshowPlaying = false;
    });
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text(
        'รายการพวงหรีด',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.black,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => AddressListPage(jobId: ''),
            ),
          );
        },
      ),
    ),
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: Colors.black)),

            if (!_isLoading && _imagesFromFirebase.isEmpty)
              const Center(
                child: Text(
                  "ไม่มีข้อมูลสำหรับที่อยู่นี้",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ),

            if (!_isLoading && _imagesFromFirebase.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                "ผู้แสดงความอาลัย:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _imagesFromFirebase.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.5,
                ),
                itemBuilder: (context, index) {
                  var imageData = _imagesFromFirebase[index];
                  String imageUrl = imageData['imageUrl'] ?? '';
                  String label = imageData['line1Text'] ?? 'ไม่มีชื่อ';

                  return GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            backgroundColor: Colors.white,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (imageUrl.isNotEmpty)
                                  Image.network(imageUrl),
                                const SizedBox(height: 8),
                                Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.black,
                                  ),
                                  child: const Text("ปิด"),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[100],
                        border: Border.all(color: Colors.grey[500]!),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],

            const SizedBox(height: 16),
            Center(
                  child: Container(
                    width: 150,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color.fromARGB(255, 0, 0, 0), Color.fromARGB(255, 91, 91, 91)], // ไล่สีแดงและส้ม
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20), // ขอบโค้ง
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullscreenImagePage(
                              images: _imagesFromFirebase,
                              initialIndex: 0,
                              pageController: _pageController,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero, // ไม่มี padding ใน TextButton
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        backgroundColor: Colors.transparent, // ไม่มีพื้นหลัง
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow, color: Colors.white, size: 32), // ไอคอนสีขาว
                          const SizedBox(width: 8), // ระยะห่างระหว่างไอคอนกับข้อความ
                          Text(
                            "เล่นสไลด์",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white, // ข้อความสีขาว
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}
}

class FullscreenImagePage extends StatefulWidget {
  final List<Map<String, dynamic>> images;
  final int initialIndex;
  final PageController pageController;

  FullscreenImagePage({
    required this.images,
    required this.initialIndex,
    required this.pageController,
  });

  @override
  _FullscreenImagePageState createState() => _FullscreenImagePageState();
}

class _FullscreenImagePageState extends State<FullscreenImagePage> with TickerProviderStateMixin {
  late PageController _pageController;
  Timer? _timer;
  bool _isSlideshowPlaying = false;
  AnimationController? _marqueeController;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
    _startSlideshow();

    _marqueeController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _marqueeController?.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  void _startSlideshow() {
    setState(() {
      _isSlideshowPlaying = true;
    });
    int currentIndex = widget.initialIndex;
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (currentIndex < widget.images.length - 1) {
        currentIndex++;
      } else {
        currentIndex = 0;
      }
      _pageController.animateToPage(
        currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  void _stopSlideshow() {
    setState(() {
      _isSlideshowPlaying = false;
    });
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              var imageData = widget.images[index];
              String imageUrl = imageData['imageUrl'] ?? '';
              return Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _sparkleController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: SparklePainter(_sparkleController.value),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.close),
                color: Colors.white,
                iconSize: 28,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  _isSlideshowPlaying ? Icons.stop : Icons.play_arrow,
                ),
                color: Colors.white,
                iconSize: 28,
                onPressed: () {
                  _isSlideshowPlaying ? _stopSlideshow() : _startSlideshow();
                },
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withOpacity(0.6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              height: 30,
              // child: _buildMarqueeText(),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildMarqueeText() {
  //   return AnimatedBuilder(
  //     animation: _marqueeController!,
  //     builder: (context, child) {
  //       return FractionalTranslation(
  //         translation: Offset(1.0 - 2.0 * _marqueeController!.value, 0.0),
  //         child: child,
  //       );
  //     },
  //     child: Text(
  //       '📞 ติดต่อโฆษณา: 081-234-5678 | 📧 Email: ads@example.com ',
  //       style: const TextStyle(
  //         color: Colors.white,
  //         fontSize: 10,
  //         fontWeight: FontWeight.bold,
  //       ),
  //       overflow: TextOverflow.ellipsis,
  //       maxLines: 1,
  //       softWrap: false,
  //     ),
  //   );
  // }
}

// -----------------------------
// ⭐ เอฟเฟกต์ดาวระยิบระยับ ⭐
// -----------------------------
class SparklePainter extends CustomPainter {
  final double progress;
  final Random _random = Random();

  SparklePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (int i = 0; i < 30; i++) {
      final dx = _random.nextDouble() * size.width;
      final dy = _random.nextDouble() * size.height;
      final radius = _random.nextDouble() * 2 + 1;
      final opacity = (sin((progress + i) * pi) * 0.5 + 0.5).clamp(0.0, 1.0);
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

