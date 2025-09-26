import 'package:flutter/material.dart';
import 'package:test/funeral_list/funeral_list_page.dart';
import 'package:google_fonts/google_fonts.dart';

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 30.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Navigator.of(context)
            .push(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 400),
                pageBuilder: (_, __, ___) =>  FuneralListPage(
                  jobId: '',
                  addressId: '',
                ),
              ),
            )
            .then((_) {
          // เมื่อ back กลับมา รีเซ็ตแอนิเมชัน
          setState(() {
            _isAnimating = false;
            _controller.reset();
          });
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startApp() {
    setState(() {
      _isAnimating = true;
    });
    _controller.forward();
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      alignment: Alignment.center,
      children: [
        // Background expanding circle
        if (_isAnimating)
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (_, child) => Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        // Main content
        AnimatedOpacity(
          opacity: _isAnimating ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisSize: MainAxisSize.min, // สำคัญ! ให้ Column อยู่กลางพอดี
                children: [
                  const Icon(Icons.local_florist, color: Colors.white, size: 100),
                  const SizedBox(height: 20),
                  Text(
                    'ยินดีต้อนรับสู่ระบบ',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.sarabun(
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _startApp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                      elevation: 6,
                      shadowColor: Colors.grey[600],
                    ),
                    child: Text(
                      'เริ่มใช้งาน',
                      style: GoogleFonts.sarabun(
                        textStyle: const TextStyle(fontSize: 18),
                      ),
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
}
}
