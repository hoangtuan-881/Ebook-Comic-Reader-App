import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE8EAF6),
              Color(0xFFFFFDE7),
              Color(0xFFD1C4E9),
              Color(0xFFBBDEFB),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 220),
            // Logo
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.red[400],
                borderRadius: BorderRadius.circular(24),
              ),
              child: Image.asset(
                'assets/logo/logo.png', // Đặt logo app tại đây
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 40),
            // Nút tiếp tục
            SizedBox(
              width: 260,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed('main');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tiếp tục',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Phân cách
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 60, height: 1, color: Colors.grey[400]),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Hoặc đăng nhập bằng',
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                ),
                Container(width: 60, height: 1, color: Colors.grey[400]),
              ],
            ),
            const SizedBox(height: 20),
            // Đăng nhập Google, Facebook
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Google
                InkWell(
                  onTap: _googleSignIn,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/icon/search.png', // icon Google
                      width: 32,
                      height: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                // Facebook
                InkWell(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/icon/Facebook_Logo_2023.png', // icon Facebook
                      width: 32,
                      height: 32,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Phiên bản app
            const Padding(
              padding: EdgeInsets.only(bottom: 24.0),
              child: Text(
                'Do An Comics-Books\nv1.0.0',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _googleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Bạn đã huỷ đăng nhập Google!')));
        return;
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      // Đồng bộ lên Firestore
      final user = userCredential.user;
      if (user != null) {
        await _createUserDocIfNotExists(user);
        Navigator.of(context).pushReplacementNamed('main');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đăng nhập Google lỗi: $e')));
    }
  }

  Future<void> _createUserDocIfNotExists(User user) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        'displayName': user.displayName ?? "",
        'email': user.email ?? "",
        'favoriteStories': [],
        'savedStories': [],
        'role': 'user',
      });
    }
  }
}
