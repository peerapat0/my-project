import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/search/SearchPage.dart';
import 'package:test/Order/backgrouds.dart';

class DisplayImagesPage extends StatefulWidget {
  final String addressId;
  final String jobId;
  final String paymentId;

  const DisplayImagesPage({
    super.key,
    required this.jobId,
    required this.addressId,
    required this.paymentId,
  });

  @override
  _DisplayImagesPageState createState() => _DisplayImagesPageState();
}

class _DisplayImagesPageState extends State<DisplayImagesPage> {
  late FirebaseFirestore _firestore;
  List<Map<String, dynamic>> _imagesFromFirebase = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchDataFromFirebase(); // โหลดข้อมูลใหม่ทุกครั้งที่หน้าเปิด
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
      print('❌ Error fetching combined image: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('รายการพวงหรีด'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AddressListPagesearch(addressId: '', jobId: ''),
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
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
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
                                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: TextButton.styleFrom(
                                        foregroundColor: Colors.black),
                                    child: const Text("ปิด"),
                                  )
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
                                color: Colors.black),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],

              const SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WreathSelectionPage(
                          jobId: widget.jobId,
                          addressId: widget.addressId,
                          paymentId: '',
                        ),
                      ),
                    );
                  },
                  child: const Text('เลือกซื้อพวงหรีด'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
