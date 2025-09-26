import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'src/login.dart';
import 'src/Register.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:test/admin/loginadmin.dart';
import 'package:test/src/OrderPage.dart';
import 'package:test/src/role_selection_page.dart';
import 'package:test/search/add_wreath_image_page.dart';
import 'package:test/search/SearchPage.dart';
import 'package:uni_links/uni_links.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    print("Firebase already initialized: $e");
  }

  FirebaseAuth.instance.setSettings(appVerificationDisabledForTesting: true);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Uri? _pendingDeepLink;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _initUniLinks();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _initUniLinks() async {
    // Cold start
    try {
      final initialUri = await getInitialUri();
      if (initialUri != null) _handleDeepLink(initialUri);
    } catch (e) {
      print("Failed to get initial URI: $e");
    }

    // Foreground / background
    _sub = uriLinkStream.listen((Uri? uri) {
      if (uri != null) _handleDeepLink(uri);
    }, onError: (err) {
      print("Error in uriLinkStream: $err");
    });
  }

void _handleDeepLink(Uri uri) {
  if (uri.scheme == 'wreathapp' && uri.host == 'address') {
    _pendingDeepLink = uri;

    // ไม่เช็คว่า FirebaseAuth.instance.currentUser != null
    // ให้ไปหน้า LoginPage ทุกครั้ง
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => LoginPage(
          pendingDeepLink: _pendingDeepLink,
          onLoginSuccess: _onLoginSuccess, // callback หลัง login
        ),
      ),
    );
  }
}


  String _getUserRole() {
    return 'buyer'; // TODO: ดึง role จริงจาก Firebase
  }

  Future<void> _goToAddressDetailByJobId(String jobId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('addresses')
          .where('job_id', isEqualTo: jobId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        final addressId = doc.id;
        final addressData = doc.data();
        final deceasedName = addressData['deceased_name'] ?? '';

        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/address_detail',
          (route) => false,
          arguments: {
            'addressId': addressId,
            'jobId': jobId,
            'deceasedName': deceasedName,
            'addressData': addressData,
          },
        );
      } else {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/order_page',
          (route) => false,
        );
      }
    } catch (e) {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/order_page',
        (route) => false,
      );
    }
  }

  void _onLoginSuccess(String role, [Uri? deepLink]) async {
  if (role == 'buyer') {
    if (deepLink != null) {
      final jobId = deepLink.queryParameters['job_id'] ?? '';
      if (jobId.isNotEmpty) {
        await _goToAddressDetailByJobId(jobId);
      } else {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
            '/order_page', (route) => false);
      }
    } else {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/order_page', (route) => false);
    }
  } else if (role == 'host') {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/role_selection', (route) => false);
  }
}
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: "My App",
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == '/address_detail') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => AddressDetailPage(
              addressId: args['addressId'],
              jobId: args['jobId'],
              deceasedName: args['deceasedName'],
              addressData: Map<String, dynamic>.from(args['addressData']),
            ),
            settings: settings,
          );
        }
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (context) => HomePage(handleDeepLink: _handleDeepLink),
            );
          case '/login':
            return MaterialPageRoute(
                builder: (context) => LoginPage(onLoginSuccess: _onLoginSuccess));
          case '/register':
            return MaterialPageRoute(builder: (context) => RegisterPage());
          case '/admin':
            return MaterialPageRoute(builder: (context) => AdminLoginPage());
          case '/order_page':
            return MaterialPageRoute(
                builder: (context) =>
                    OrderPage(addressId: '', jobId: '', paymentId: ''));
          case '/role_selection':
            return MaterialPageRoute(builder: (context) => RoleSelectionPage());
          default:
            return null;
        }
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final void Function(Uri) handleDeepLink;
  final Uri? scannedDeepLink;

  const HomePage({super.key, required this.handleDeepLink, this.scannedDeepLink});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/02.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 20,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.admin_panel_settings, size: 40, color: Colors.black),
              onPressed: () {
                Navigator.pushNamed(context, '/admin');
              },
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "พวงหรีดดิจิตอล",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 50),
            _buildButton(context, "Login", scannedDeepLink),
              const SizedBox(height: 20),
              _buildButton(context, "Register", null),
            ],
          ),
        ],
      ),
    );
  }

Widget _buildButton(BuildContext context, String text, Uri? pendingDeepLink) {
  return InkWell(
    onTap: () {
      if (text == "Login") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LoginPage(
              pendingDeepLink: pendingDeepLink,
              onLoginSuccess: (role, [deepLink]) {
                // ใช้ของ _MyAppState โดยตรง
                (context.findAncestorStateOfType<_MyAppState>())
                    ?._onLoginSuccess(role, deepLink ?? pendingDeepLink);
              },
            ),
          ),
        );
      } else if (text == "Register") {
        Navigator.pushNamed(context, '/register');
      }
    },
    child: Container(
      width: 300,
      height: 100,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('images/11.png'),
          fit: BoxFit.contain,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}


}