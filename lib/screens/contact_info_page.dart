import 'package:flutter/material.dart';

class ContactInfoPage extends StatelessWidget {
  const ContactInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: Colors.yellow[700], size: 32),
            onPressed: () => Navigator.pop(context),
            padding: const EdgeInsets.only(right: 12),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "THÔNG TIN LIÊN HỆ",
                style: TextStyle(
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              const Text(
                "Nhóm: 1\n\n"
                "Hoàng Minh Tuấn - 2001224525\n\n"
                "Nguyễn Thị Thanh Hải - 2001221140\n\n"
                "Điện thoại: 0000 000 0000\n\n"
                "Email: info@test.com.vn",
                style: TextStyle(color: Colors.amber, fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
