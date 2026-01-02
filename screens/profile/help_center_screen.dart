
import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {

  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Trung Tâm Hỗ Trợ'),
      ),
      body: ListView(
        children: [
          // Search
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm câu hỏi...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Câu hỏi thường gặp
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Câu hỏi thường gặp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                _buildFAQItem('Làm thế nào để đặt hàng?'),
                _buildFAQItem('Chính sách đổi trả như thế nào?'),
                _buildFAQItem('Tôi có thể theo dõi đơn hàng ở đâu?'),
                _buildFAQItem('Làm sao để liên hệ với người bán?'),
                _buildFAQItem('Các phương thức thanh toán?'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Liên hệ
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildContactItem(Icons.chat_bubble_outline, 'Chat với CSKH', 'Trực tuyến'),
                _buildContactItem(Icons.phone_outlined, 'Hotline', '1900 xxxx'),
                _buildContactItem(Icons.email_outlined, 'Email', 'support@shopee.vn'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.help_outline, color: Color(0xFFEE4D2D), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(question)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFEE4D2D)),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {},
    );
  }
}