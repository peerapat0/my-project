import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test/src/Register.dart';

class LoginPage extends StatefulWidget {
  final Function(String role, [Uri? pendingDeepLink])? onLoginSuccess;
  final Uri? pendingDeepLink; // deep link ที่ส่งมาจาก main.dart

  const LoginPage({Key? key, this.onLoginSuccess, this.pendingDeepLink}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? selectedRole; // เก็บบทบาทที่เลือก (buyer / host)
  bool isLoading = false;

  Future<void> _login(BuildContext context) async {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วนและเลือกบทบาท")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: usernameController.text.trim())
          .get();

      if (querySnapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่พบบัญชีนี้")),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      final email = querySnapshot.docs.first.data()['email'];

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: passwordController.text.trim(),
      );

      // หลัง login สำเร็จ ให้เรียก callback main.dart ส่ง role และ pendingDeepLink
      if (widget.onLoginSuccess != null) {
        widget.onLoginSuccess!(selectedRole!, widget.pendingDeepLink);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เข้าสู่ระบบสำเร็จ!")),
      );
    } on FirebaseAuthException catch (e) {
      String message = "เกิดข้อผิดพลาด";
      if (e.code == 'wrong-password') {
        message = "รหัสผ่านไม่ถูกต้อง";
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // ป้องกันย้อนกลับ
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("images/02.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("สวัสดี!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                "กรอกข้อมูลของคุณเพื่อล็อกอินเข้าสู่ระบบ",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person),
                  labelText: "ชื่อผู้ใช้",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock),
                  labelText: "รหัสผ่าน",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButtonFormField<String>(
                  value: selectedRole,
                  items: const [
                    DropdownMenuItem(
                      value: 'buyer',
                      child: Row(
                        children: [
                          Icon(Icons.local_florist, color: Colors.deepOrange),
                          SizedBox(width: 10),
                          Text('ผู้สั่งซื้อ'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'host',
                      child: Row(
                        children: [
                          Icon(Icons.home, color: Colors.blueAccent),
                          SizedBox(width: 10),
                          Text('เจ้าภาพงาน'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => selectedRole = value),
                  decoration: InputDecoration(
                    labelText: 'เลือกบทบาท',
                    labelStyle: TextStyle(color: Colors.black54),
                    border: InputBorder.none,
                  ),
                  dropdownColor: Colors.white,
                  icon: Icon(Icons.arrow_drop_down, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 20),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                elevation: 5,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.yellow, Colors.orange]),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: isLoading
                        ? null
                        : () async {
                            await _login(context);
                            if (widget.onLoginSuccess != null) {
                              widget.onLoginSuccess!(selectedRole!, widget.pendingDeepLink);
                            }
                          },

                    splashColor: Colors.white.withOpacity(0.3),
                    highlightColor: Colors.transparent,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.5,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                shadows: [
                                  Shadow(
                                    offset: Offset(1, 1),
                                    blurRadius: 2,
                                    color: Colors.white70,
                                  )
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("สมัครบัญชี?", style: TextStyle(color: Colors.black)),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RegisterPage(
                            pendingDeepLink: widget.pendingDeepLink,
                            onLoginSuccess: widget.onLoginSuccess,
                          ),
                        ),
                      );

                    },
                    child: const Text("สมัครสมาชิก", style: TextStyle(color: Colors.blueAccent)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
