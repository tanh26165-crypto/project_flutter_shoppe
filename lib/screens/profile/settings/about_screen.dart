import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Về Shopee'),
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEE4D2D),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.shopping_bag, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Shopee',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Phiên bản 2.125.00',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildInfoItem('Nhà phát triển', 'Shopee Vietnam'),
                _buildInfoItem('Kích thước', '85.2 MB'),
                _buildInfoItem('Yêu cầu hệ điều hành', 'Android 5.0 trở lên'),
                _buildInfoItem('Số lượt tải', '100 triệu+'),
                _buildInfoItem('Đánh giá', '4.5 ⭐ (2.5M đánh giá)'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: const Text('Kiểm tra cập nhật'),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bạn đang sử dụng phiên bản mới nhất')),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Giấy phép mã nguồn mở'),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Về chúng tôi', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(
                  'Shopee là nền tảng thương mại điện tử hàng đầu Đông Nam Á và Đài Loan. Ra mắt vào năm 2015, Shopee đã trở thành nền tảng mua sắm trực tuyến được yêu thích nhất tại nhiều thị trường.',
                  style: TextStyle(fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                '© 2024 Shopee. All Rights Reserved.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.grey)),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}