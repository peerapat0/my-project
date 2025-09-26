// import 'package:flutter/material.dart';
// import 'package:test/src/OrderPage.dart';

// import 'package:test/src/login.dart';

// class RoleuserPage extends StatelessWidget {
  
//   const RoleuserPage({super.key,});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.exit_to_app), // ใช้ไอคอนล็อกเอ้าท์
//           onPressed: () {
//             // เมื่อกดปุ่มล็อกเอ้าท์ จะทำการไปที่หน้า LoginPage
//             Navigator.pushAndRemoveUntil(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => LoginPage(),
//               ),
//               (Route<dynamic> route) => false, // ลบหน้าเดิมทิ้ง
//             );
//           },
//         ),
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('images/02.png'), // เส้นทางของภาพพื้นหลังแรก
//             fit: BoxFit.cover, // ปรับขนาดให้ภาพครอบคลุมหน้าจอ
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Button with background for "สร้างพวงหรีด"
//               Container(
//                 width: 300,
//                 height: 90,
//                 decoration: BoxDecoration(
//                   image: const DecorationImage(
//                     image: AssetImage('images/11.png'), // Background for the button
//                     fit: BoxFit.contain,
//                   ),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => const OrderPage(addressId: '',jobId:'',paymentId: '',),
//                       ),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.transparent, // Make button transparent
//                     shadowColor: Colors.transparent, // Remove button shadow
//                   ),
//                   child: const Text(
//                     "สร้างพวงหรีด",
//                     style: TextStyle(fontSize: 20, color: Color.fromARGB(255, 0, 0, 0)),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               // Button with background for "เจ้าภาพ"
              
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
