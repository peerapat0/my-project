import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSlideshowSpeedPage extends StatefulWidget {
  const AdminSlideshowSpeedPage({Key? key}) : super(key: key);

  @override
  _AdminSlideshowSpeedPageState createState() =>
      _AdminSlideshowSpeedPageState();
}

class _AdminSlideshowSpeedPageState extends State<AdminSlideshowSpeedPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _speed = 3; // ค่า default
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSpeed();
  }

  Future<void> _loadSpeed() async {
    final doc = await _firestore.collection('settings').doc('slideshow').get();
    if (doc.exists) {
      final data = doc.data();
      if (data != null && data['speed'] != null) {
        setState(() {
          _speed = data['speed'] is int
              ? data['speed']
              : int.tryParse(data['speed'].toString()) ?? 3;
        });
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _updateSpeed(int newSpeed) async {
    if (newSpeed < 1) newSpeed = 1; // กำหนดขั้นต่ำ 1 วินาที
    await _firestore
        .collection('settings')
        .doc('slideshow')
        .set({'speed': newSpeed}, SetOptions(merge: true));
    setState(() => _speed = newSpeed);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ปรับความเร็วสไลด์เป็น $newSpeed วินาที')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - ปรับความเร็วสไลด์'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Text(
                    'ความเร็วปัจจุบัน: $_speed วินาที',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  Slider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$_speed วินาที',
                    value: _speed.toDouble(),
                    onChanged: (value) {
                      setState(() {
                        _speed = value.toInt();
                      });
                    },
                    onChangeEnd: (value) {
                      _updateSpeed(value.toInt());
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _updateSpeed(_speed),
                    child: const Text('บันทึกความเร็ว'),
                  ),
                ],
              ),
            ),
    );
  }
}
