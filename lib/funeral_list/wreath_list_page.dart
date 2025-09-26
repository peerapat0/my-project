// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:test/host/address_list_page.dart';
// import 'package:test/Order/backgrouds.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';


// import 'dart:math';

class WreathListPage extends StatefulWidget {
   final String addressId;
  final String? deceasedName;
  final String jobId;  // รับ jobId ที่นี่
  final Map<String, dynamic> addressData;

  const WreathListPage({
    required this.addressId,
    this.jobId = '',  // ตั้งค่า default value สำหรับ jobId
    this.deceasedName,
    required this.addressData,
  });

  @override
  WreathListPageState createState() => WreathListPageState();
}

class WreathListPageState extends State<WreathListPage> {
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
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),

      // เรียกข้อมูลแบบเรียลไทม์
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('image_texts')
            .where('addressId', isEqualTo: widget.addressId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.black),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "ไม่มีข้อมูลสำหรับที่อยู่นี้",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final images = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            data['imageUrl'] = data['combinedImage'] ?? '';
            return data;
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "ผู้แสดงความอาลัย:",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                // แสดงรายการพวงหรีด
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: images.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.5,
                  ),
                  itemBuilder: (context, index) {
                    final imageData = images[index];
                    final imageUrl = imageData['imageUrl'] ?? '';
                    final label = imageData['line1Text'] ?? 'ไม่มีชื่อ';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullScreenImagePage(
                              imageUrl: imageUrl,
                              label: label,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[500]!),
                        ),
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

                const SizedBox(height: 24),

                // ปุ่มเล่นสไลด์
               // ปุ่มเล่นสไลด์
                  Center(
                    child: Container(
                      width: 150,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.black, Color.fromARGB(255, 91, 91, 91)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullscreenImagePage(
                                addressId: widget.addressId, // ส่ง addressId ที่ใช้ดึงข้อมูล
                                initialIndex: 0,
                              ),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.play_arrow, color: Colors.white, size: 32),
                            SizedBox(width: 8),
                            Text(
                              "เล่นสไลด์",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

              ],
            ),
          );
        },
      ),
    );
  }
}
class FullscreenImagePage extends StatefulWidget {
  final String addressId;
  final int initialIndex;

  const FullscreenImagePage({
    required this.addressId,
    this.initialIndex = 0,
  });

  @override
  _FullscreenImagePageState createState() => _FullscreenImagePageState();
}

class _FullscreenImagePageState extends State<FullscreenImagePage>
    with TickerProviderStateMixin {
  late PageController _pageController;
  Timer? _slideshowTimer;
  Timer? _hideTimer;
  Timer? _effectSwitchTimer;

  bool _isSlideshowPlaying = false;
  bool _showControls = true;

  AnimationController? _marqueeController;
  late AnimationController _sparkleController;

  String _adText = '';
  List<Map<String, dynamic>> _images = [];
  int _currentPage = 0;
  int _currentEffectIndex = 0;

  /// ค่า default ของความเร็วสไลด์ (วินาที)
  Duration _slideInterval = const Duration(seconds: 3);

  /// Fade animation สำหรับภาพสุดท้าย
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: widget.initialIndex);
    _currentPage = widget.initialIndex;

    _marqueeController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(_fadeController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSlideshow();
      _startEffectSwitchTimer();
    });

    _startHideTimer();
    _listenAdvertisements();
    _listenSlideSpeed();
  }

  void _listenSlideSpeed() {
    FirebaseFirestore.instance
        .collection('settings')
        .doc('slideshow')
        .snapshots()
        .listen((doc) {
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['speed'] != null) {
          int seconds = data['speed'] is int
              ? data['speed']
              : int.tryParse(data['speed'].toString()) ?? 3;
          if (seconds < 1) seconds = 1;
          setState(() {
            _slideInterval = Duration(seconds: seconds);
          });
          if (_isSlideshowPlaying) _startSlideshow();
        }
      }
    });
  }

  void _listenAdvertisements() {
    FirebaseFirestore.instance
        .collection('advertisements')
        .where('active', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      final defaultText =
          '📞 ติดต่อโฆษณา: 081-234-5678 | 📧 Email: ads@example.com';

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _adText = defaultText +
              ' | ' +
              snapshot.docs
                  .map((doc) {
                    final data = doc.data();
                    return data['text'] ?? '';
                  })
                  .where((text) => text.isNotEmpty)
                  .join(' | ');
        });
      } else {
        setState(() {
          _adText = defaultText;
        });
      }
    });
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _hideTimer?.cancel();
    _effectSwitchTimer?.cancel();
    _pageController.dispose();
    _marqueeController?.dispose();
    _sparkleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _startEffectSwitchTimer() {
    _effectSwitchTimer?.cancel();
    _effectSwitchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      // logic เปลี่ยนเอฟเฟกต์
    });
  }

  void _startSlideshow() {
    setState(() => _isSlideshowPlaying = true);

    _slideshowTimer?.cancel();
    _slideshowTimer = Timer.periodic(_slideInterval, (_) async {
      if (!mounted || _images.isEmpty) return;

      if (_currentPage == _images.length - 1) {
        // ถึงภาพสุดท้าย ทำ fade-out
        await _fadeController.forward();
        _currentPage = 0;
        _pageController.jumpToPage(_currentPage);
        _fadeController.reverse();
      } else {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _stopSlideshow() {
    _slideshowTimer?.cancel();
    setState(() => _isSlideshowPlaying = false);
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      setState(() => _showControls = false);
    });
  }

  void _onTapScreen() {
    setState(() => _showControls = true);
    _startHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('image_texts')
            .where('addressId', isEqualTo: widget.addressId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final newImages = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'imageUrl': data['combinedImage'] ?? '',
              'label': data['line1Text'] ?? '',
            };
          }).toList();

          if (!listEquals(_images, newImages)) {
            _images = newImages;
          }

          if (_images.isEmpty) {
            return const Center(
              child: Text(
                "ไม่มีรูปภาพ",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _onTapScreen,
            child: Stack(
              children: [
                _buildPageView(),
                _buildCloseButton(),
                _buildPlayPauseButton(),
                _buildAdMarquee(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageView() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: child,
        );
      },
      child: PageView.builder(
        controller: _pageController,
        itemCount: _images.length,
        onPageChanged: (index) => _currentPage = index,
        itemBuilder: (context, index) {
          final imageData = _images[index];
          final imageUrl = imageData['imageUrl'] ?? '';

          return Stack(
            children: [
              Positioned.fill(
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
              Positioned.fill(child: _buildEffectWidget()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCloseButton() {
    return Positioned(
      top: 40,
      left: 20,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: _circleButton(
          icon: Icons.close,
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Widget _buildPlayPauseButton() {
    return Positioned(
      top: 40,
      right: 20,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: _circleButton(
          icon: _isSlideshowPlaying ? Icons.stop : Icons.play_arrow,
          onPressed: () {
            if (_isSlideshowPlaying) {
              _stopSlideshow();
            } else {
              _startSlideshow();
            }
            _onTapScreen();
          },
        ),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.6),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon),
        color: Colors.white,
        iconSize: 28,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildAdMarquee() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          border: const Border(
            top: BorderSide(color: Colors.white30, width: 0.5),
            bottom: BorderSide(color: Colors.white30, width: 0.5),
          ),
        ),
        child: _buildMarqueeText(),
      ),
    );
  }

  Widget _buildEffectWidget() {
    return AnimatedBuilder(
      animation: _sparkleController,
      builder: (context, child) {
        final progress = _sparkleController.value;

        switch (_currentEffectIndex) {
          case 0:
            return CustomPaint(painter: SparklePainter(progress));
          default:
            return Container();
        }
      },
    );
  }

  Widget _buildMarqueeText() {
    return AnimatedBuilder(
      animation: _marqueeController!,
      builder: (context, child) {
        return FractionalTranslation(
          translation: Offset(1.0 - 2.0 * _marqueeController!.value, 0.0),
          child: child,
        );
      },
      child: Text(
        _adText.isNotEmpty
            ? _adText
            : '📞 ติดต่อโฆษณา: 081-234-5678 | 📧 Email: ads@example.com ',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
      ),
    );
  }
}

class SparklePainter extends CustomPainter {
  final double progress;
  SparklePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // วาดเอฟเฟกต์ประกาย
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}


class FullScreenImagePage extends StatelessWidget {
  final String imageUrl;
  final String label;

  const FullScreenImagePage({
    Key? key,
    required this.imageUrl,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // พื้นหลังดำเต็มจอ
      body: GestureDetector(
        onTap: () => Navigator.pop(context), // แตะที่ไหนก็ปิดได้
        child: Stack(
          children: [
            Center(
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                decoration: BoxDecoration(
                  // ใส่ background โปร่งแสง พร้อมขอบโค้ง
                  color: const Color.fromARGB(136, 255, 255, 255),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.8),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    // ใส่ gradient เล็กๆ ในตัวหนังสือ (ต้องใช้ ShaderMask)
                    color: Color.fromARGB(255, 0, 0, 0),
                    shadows: [
                      Shadow(
                        offset: Offset(0, 2),
                        blurRadius: 6,
                        color: Color.fromARGB(221, 255, 255, 255),
                      ),
                      Shadow(
                        offset: Offset(0, 0),
                        blurRadius: 12,
                        color: Color.fromARGB(255, 255, 255, 255),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: ClipOval(
                child: Material(
                  color: const Color.fromARGB(137, 255, 255, 255), // background ปุ่ม แบบโปร่งแสง
                  child: InkWell(
                    splashColor: Colors.white24,
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.close, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
