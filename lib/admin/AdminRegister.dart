// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class AdminRegisterPage extends StatefulWidget {
//   @override
//   _AdminRegisterPageState createState() => _AdminRegisterPageState();
// }

// class _AdminRegisterPageState extends State<AdminRegisterPage> {
//   final TextEditingController _usernameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController = TextEditingController();

//   Future<void> _register(BuildContext context) async {
//     if (_usernameController.text.trim().isEmpty ||
//         emailController.text.trim().isEmpty ||
//         passwordController.text.trim().isEmpty ||
//         confirmPasswordController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วน")),
//       );
//       return;
//     }

//     if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("รหัสผ่านไม่ตรงกัน")),
//       );
//       return;
//     }

//     try {
//       // ตรวจสอบว่า username ซ้ำหรือไม่
//       QuerySnapshot querySnapshot = await FirebaseFirestore.instance
//           .collection('users')
//           .where('username', isEqualTo: _usernameController.text.trim())
//           .get();

//       if (querySnapshot.docs.isNotEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("ชื่อผู้ใช้นี้ถูกใช้ไปแล้ว")),
//         );
//         return;
//       }

//       // สร้างผู้ใช้ใหม่ใน Firebase Auth
//       UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: emailController.text.trim(),
//         password: passwordController.text.trim(),
//       );

//       // เพิ่มข้อมูลผู้ใช้ใน Firestore
//       await FirebaseFirestore.instance.collection('users').add({
//         'username': _usernameController.text.trim(),
//         'email': emailController.text.trim(),
//         'isAdmin': true, // กำหนดเป็นแอดมิน
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("สมัครสมาชิกสำเร็จ!")),
//       );

//       // ไปที่หน้า Login
//       Navigator.pop(context);
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.message ?? "เกิดข้อผิดพลาด")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Register'),
//         backgroundColor: Colors.blue.shade800,
//       ),
//       body: SingleChildScrollView(
//         child: Container(
//           height: MediaQuery.of(context).size.height, 
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.blue.shade800, Colors.blue.shade400],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center, 
//             children: [
//               const Text(
//                 "Admin Register",
//                 style: TextStyle(
//                     fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
//               ),
//               const SizedBox(height: 30),
//               _buildTextField(
//                 controller: _usernameController,
//                 icon: Icons.person,
//                 label: "ชื่อผู้ใช้",
//               ),
//               const SizedBox(height: 15),
//               _buildTextField(
//                 controller: emailController,
//                 icon: Icons.email,
//                 label: "อีเมล",
//               ),
//               const SizedBox(height: 15),
//               _buildTextField(
//                 controller: passwordController,
//                 icon: Icons.lock,
//                 label: "รหัสผ่าน",
//                 obscureText: true,
//               ),
//               const SizedBox(height: 15),
//               _buildTextField(
//                 controller: confirmPasswordController,
//                 icon: Icons.lock,
//                 label: "ยืนยันรหัสผ่าน",
//                 obscureText: true,
//               ),
//               const SizedBox(height: 30),
//               GestureDetector(
//                 onTap: () => _register(context),
//                 child: Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   alignment: Alignment.center,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.green.shade700, Colors.green.shade400],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black45,
//                         blurRadius: 10,
//                         offset: Offset(0, 5),
//                       ),
//                     ],
//                   ),
//                   child: const Text(
//                     "Register",
//                     style: TextStyle(
//                         fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context); 
//                 },
//                 child: const Text(
//                   "มีบัญชีแล้ว? เข้าสู่ระบบ",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(fontSize: 16, color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required IconData icon,
//     required String label,
//     bool obscureText = false,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscureText,
//       decoration: InputDecoration(
//         prefixIcon: Icon(icon, color: Colors.blue.shade700),
//         labelText: label,
//         labelStyle: TextStyle(color: Colors.blue.shade700),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         filled: true,
//         fillColor: Colors.white,
//       ),
//     );
//   }
// }
