import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:test/src/login.dart';

class RegisterPage extends StatefulWidget {
  
 final Uri? pendingDeepLink;
  final Function(String role, [Uri? deepLink])? onLoginSuccess;

  RegisterPage({super.key, this.pendingDeepLink, this.onLoginSuccess});
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _registerUser() async {
  String email = _emailController.text.trim();
  String password = _passwordController.text.trim();
  String confirmPassword = _confirmPasswordController.text.trim();
  String username = _usernameController.text.trim();

  if (username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
    _showMessage("กรุณากรอกข้อมูลให้ครบถ้วน", Colors.red);
    return;
  }

  if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
    _showMessage("อีเมลไม่ถูกต้อง", Colors.red);
    return;
  }

  if (password.length < 6) {
    _showMessage("รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร", Colors.red);
    return;
  }

  if (password != confirmPassword) {
    _showMessage("รหัสผ่านไม่ตรงกัน", Colors.red);
    return;
  }

  setState(() {
    _isLoading = true;
  });

  try {
    UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (userCredential.user != null) {
      print("✅ User registered successfully: ${userCredential.user!.uid}");
      print("✅ Email: ${userCredential.user!.email}");

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'username': username,
        'email': email,
        'createdAt': Timestamp.now(),
      });

      _showMessage("สมัครสมาชิกสำเร็จ", Colors.green);

      // ออกจากระบบก่อนเพื่อให้ไป login ใหม่
      await FirebaseAuth.instance.signOut();

      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LoginPage(
              pendingDeepLink: widget.pendingDeepLink,
              onLoginSuccess: widget.onLoginSuccess,
            ),
          ),
        );
      });
    }
  } on FirebaseAuthException catch (e) {
    print("❌ FirebaseAuthException Error Code: ${e.code}");
    print("❌ FirebaseAuthException Message: ${e.message}");
    
    String errorMessage = "เกิดข้อผิดพลาด";
    if (e.code == 'email-already-in-use') {
      errorMessage = "อีเมลนี้ถูกใช้งานแล้ว";
    } else if (e.code == 'invalid-email') {
      errorMessage = "รูปแบบอีเมลไม่ถูกต้อง";
    } else if (e.code == 'weak-password') {
      errorMessage = "รหัสผ่านอ่อนเกินไป";
    } else {
      errorMessage = e.message ?? "เกิดข้อผิดพลาดที่ไม่ทราบสาเหตุ";
    }
    _showMessage(errorMessage, Colors.red);
  } catch (e) {
    print("❌ Unexpected error: $e");
    _showMessage("เกิดข้อผิดพลาด: ${e.toString()}", Colors.red);
  }

  setState(() {
    _isLoading = false;
  });
}


  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("images/02.png", fit: BoxFit.cover),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
              child: Card(
                color: Colors.black.withOpacity(0.6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("สร้างบัญชีใหม่", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 20),
                      _buildTextField(_usernameController, "ชื่อผู้ใช้", Icons.person),
                      const SizedBox(height: 15),
                      _buildTextField(_emailController, "อีเมล", Icons.email),
                      const SizedBox(height: 15),
                      _buildTextField(_passwordController, "รหัสผ่าน", Icons.lock, obscureText: true),
                      const SizedBox(height: 15),
                      _buildTextField(_confirmPasswordController, "ยืนยันรหัสผ่าน", Icons.lock_outline, obscureText: true),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: _isLoading ? null : _registerUser,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Colors.yellow, Colors.orange]),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text("สมัครสมาชิก", style: TextStyle(fontSize: 18)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("มีบัญชีอยู่แล้ว?", style: TextStyle(color: Colors.white)),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LoginPage(
                                          pendingDeepLink: widget.pendingDeepLink,
                                          onLoginSuccess: widget.onLoginSuccess,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "เข้าสู่ระบบ",
                                    style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white54),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.blueAccent),
          borderRadius: BorderRadius.circular(10),
        ),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
      ),
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
    );
  }
}
