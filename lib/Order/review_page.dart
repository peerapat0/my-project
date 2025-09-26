import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/search/add_wreath_image_page.dart';

class ReviewPage extends StatefulWidget {
  final String jobId;
  final String addressId;
  final String paymentId;

  const ReviewPage({
    Key? key,
    required this.jobId,
    required this.addressId,
    required this.paymentId,
  }) : super(key: key);

  @override
  _ReviewPageState createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  double _rating = 0;
  final TextEditingController _reviewController = TextEditingController();

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณาให้คะแนนก่อนส่งรีวิว")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'rating': _rating,
        'comment': _reviewController.text.isNotEmpty ? _reviewController.text : 'ไม่มีความคิดเห็น',
        'timestamp': Timestamp.now(),
        'jobId': widget.jobId,
        'addressId': widget.addressId,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("รีวิวของคุณถูกบันทึกเรียบร้อย!")),
      );

      setState(() {
        _rating = 0;
        _reviewController.clear();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DisplayImagesPage(
            jobId: widget.jobId,
            addressId: widget.addressId,
            paymentId: widget.paymentId,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาด กรุณาลองใหม่!")),
      );
    }
  }

  Future<void> _skipReview() async {
    // ส่งค่าแค่คะแนนดาวไปโดยไม่กรอกความคิดเห็น
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณาให้คะแนนก่อนข้าม")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('reviews').add({
        'rating': _rating,
        'comment': 'ไม่มีความคิดเห็น',
        'timestamp': Timestamp.now(),
        'jobId': widget.jobId,
        'addressId': widget.addressId,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("รีวิวของคุณถูกบันทึกเรียบร้อย!")),
      );

      setState(() {
        _rating = 0;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DisplayImagesPage(
            jobId: widget.jobId,
            addressId: widget.addressId,
            paymentId: widget.paymentId,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาด กรุณาลองใหม่!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ให้คะแนนรีวิว")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text("ให้คะแนนของคุณ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating.toInt() ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 40,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = (index + 1).toDouble();
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _reviewController,
              decoration: const InputDecoration(
                labelText: "ความคิดเห็นของคุณ",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitReview,
              child: const Text("ส่งรีวิว"),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _skipReview,
              child: const Text("ข้ามการให้ความคิดเห็น"),
            ),
          ],
        ),
      ),
    );
  }
}
