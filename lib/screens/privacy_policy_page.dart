import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text(
                "CHÍNH SÁCH BẢO MẬT",
                style: TextStyle(
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              const Text(
                '''Chúng tôi cam kết bảo mật mọi thông tin cá nhân của người dùng. Thông tin của bạn chỉ được sử dụng với mục đích nâng cao trải nghiệm, cải thiện chất lượng dịch vụ và tuyệt đối không chia sẻ cho bên thứ ba nếu không có sự đồng ý của bạn.

Khi sử dụng ứng dụng, bạn có thể được yêu cầu cung cấp một số thông tin cá nhân như email, số điện thoại. Những thông tin này chỉ sử dụng cho mục đích quản lý tài khoản, hỗ trợ khách hàng và các thông báo quan trọng.

Chúng tôi áp dụng các biện pháp kỹ thuật và tổ chức phù hợp để bảo vệ thông tin cá nhân của bạn khỏi truy cập trái phép, tiết lộ hoặc phá hoại.

Nếu có bất kỳ câu hỏi nào về chính sách bảo mật, vui lòng liên hệ qua email: info@test.com.vn.''',
                style: TextStyle(color: Colors.white, fontSize: 17),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Đồng ý',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
