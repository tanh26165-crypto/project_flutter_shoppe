import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Chính sách bảo mật'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Chính Sách Bảo Mật',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Cập nhật lần cuối: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 24),
          _buildSection(
            '1. Thu thập thông tin',
            'Chúng tôi thu thập thông tin cá nhân của bạn bao gồm tên, số điện thoại, địa chỉ email và địa chỉ giao hàng khi bạn đăng ký tài khoản và sử dụng dịch vụ của chúng tôi.',
          ),
          _buildSection(
            '2. Sử dụng thông tin',
            'Thông tin của bạn được sử dụng để:\n• Xử lý đơn hàng và giao hàng\n• Cải thiện trải nghiệm người dùng\n• Gửi thông báo về đơn hàng và khuyến mãi\n• Hỗ trợ khách hàng',
          ),
          _buildSection(
            '3. Bảo vệ thông tin',
            'Chúng tôi cam kết bảo vệ thông tin cá nhân của bạn bằng các biện pháp bảo mật tiên tiến. Thông tin của bạn được mã hóa và lưu trữ an toàn.',
          ),
          _buildSection(
            '4. Chia sẻ thông tin',
            'Chúng tôi không chia sẻ thông tin cá nhân của bạn với bên thứ ba, trừ khi được yêu cầu bởi pháp luật hoặc cần thiết để hoàn thành đơn hàng.',
          ),
          _buildSection(
            '5. Quyền của bạn',
            'Bạn có quyền truy cập, chỉnh sửa, hoặc xóa thông tin cá nhân của mình bất kỳ lúc nào thông qua cài đặt tài khoản.',
          ),
          _buildSection(
            '6. Liên hệ',
            'Nếu bạn có bất kỳ câu hỏi nào về chính sách bảo mật này, vui lòng liên hệ với chúng tôi qua email: privacy@shopee.vn',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }
}

// ============================================
// FILE: lib/screens/profile/settings/terms_screen.dart
// ============================================
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Điều khoản dịch vụ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Điều Khoản Sử Dụng Dịch Vụ',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Có hiệu lực từ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 24),
          _buildSection(
            '1. Chấp nhận điều khoản',
            'Bằng việc truy cập và sử dụng ứng dụng này, bạn đồng ý tuân thủ các điều khoản và điều kiện sử dụng được quy định dưới đây.',
          ),
          _buildSection(
            '2. Tài khoản người dùng',
            'Bạn chịu trách nhiệm duy trì tính bảo mật của tài khoản và mật khẩu của mình. Bạn đồng ý chịu trách nhiệm cho tất cả các hoạt động diễn ra dưới tài khoản của bạn.',
          ),
          _buildSection(
            '3. Quy định mua bán',
            '• Người mua cam kết thanh toán đầy đủ cho đơn hàng\n• Người bán cam kết giao hàng đúng mô tả\n• Mọi tranh chấp sẽ được giải quyết theo chính sách của Shopee\n• Shopee có quyền hủy đơn hàng vi phạm quy định',
          ),
          _buildSection(
            '4. Nội dung người dùng',
            'Bạn chịu trách nhiệm về nội dung bạn đăng tải lên nền tảng. Nội dung không được vi phạm pháp luật, xúc phạm, hoặc vi phạm quyền của người khác.',
          ),
          _buildSection(
            '5. Chính sách hoàn trả',
            'Sản phẩm có thể được hoàn trả trong vòng 7 ngày nếu:\n• Sản phẩm bị lỗi do nhà sản xuất\n• Sản phẩm không đúng mô tả\n• Sản phẩm bị hư hỏng trong quá trình vận chuyển',
          ),
          _buildSection(
            '6. Miễn trừ trách nhiệm',
            'Shopee không chịu trách nhiệm về:\n• Chất lượng sản phẩm của người bán\n• Tranh chấp giữa người mua và người bán\n• Thiệt hại gián tiếp do sử dụng dịch vụ',
          ),
          _buildSection(
            '7. Thay đổi điều khoản',
            'Chúng tôi có quyền thay đổi các điều khoản này bất kỳ lúc nào. Những thay đổi sẽ có hiệu lực ngay khi được đăng tải trên ứng dụng.',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }
}