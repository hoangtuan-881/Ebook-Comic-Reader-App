import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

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
            crossAxisAlignment:
                CrossAxisAlignment.stretch, // Cho nút dài đủ rộng
            children: [
              const SizedBox(height: 20),
              const Text(
                "ĐIỀU KHOẢN SỬ DỤNG",
                style: TextStyle(
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              const Text(
                '''Chào mừng bạn đến với ứng dụng Comics Books - ứng dụng đọc truyện tranh bản quyền của Nhà xuất bản Nhóm 1.

Với Comics Books, bạn sẽ được đọc những bộ truyện tranh với đa dạng thể loại về nội dung. Truyện sẽ được cập nhật định kỳ theo lịch phát hành.

Cùng với việc sử dụng ứng dụng Comics Books, bạn đã đồng ý tuân thủ các quy định và ràng buộc của Nhà xuất bản nhóm 1. Bạn vui lòng đọc kỹ các điều khoản sử dụng và tuân thủ một cách hợp tác, nhờ đó Nhà xuất bản Nhóm 1 có thể phục vụ bạn ngày càng tốt hơn.

Nếu bạn có bất cứ câu hỏi hoặc thắc mắc nào về những điều khoản dưới đây, vui lòng liên hệ với chúng tôi qua địa chỉ info@test.com.vn hoặc số điện thoại 0000 000 0000 trong giờ hành chính, vào các ngày từ thứ 2 đến thứ 6 trong tuần.

Lưu ý các điều khoản sử dụng dưới đây Nhà xuất bản Nhóm 1 có thể xem xét lại và thay đổi bất cứ lúc nào. Vì vậy bạn nên thường xuyên theo dõi để cập nhật thông tin.''',
                style: TextStyle(color: Colors.white, fontSize: 17),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow[700],
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
