import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _orderUpdates = true;
  bool _promotions = true;
  bool _chatMessages = true;
  bool _reviewReminders = false;
  bool _priceDrops = true;
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Cài đặt thông báo'),
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Thông báo về đơn hàng',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Cập nhật đơn hàng'),
                  subtitle: const Text('Thông báo về trạng thái đơn hàng', style: TextStyle(fontSize: 12)),
                  value: _orderUpdates,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _orderUpdates = val),
                ),
                SwitchListTile(
                  title: const Text('Nhắc nhở đánh giá'),
                  subtitle: const Text('Nhắc đánh giá sản phẩm đã mua', style: TextStyle(fontSize: 12)),
                  value: _reviewReminders,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _reviewReminders = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Thông báo khuyến mãi',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Ưu đãi & khuyến mãi'),
                  subtitle: const Text('Thông báo về các chương trình ưu đãi', style: TextStyle(fontSize: 12)),
                  value: _promotions,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _promotions = val),
                ),
                SwitchListTile(
                  title: const Text('Giảm giá sản phẩm'),
                  subtitle: const Text('Thông báo khi sản phẩm yêu thích giảm giá', style: TextStyle(fontSize: 12)),
                  value: _priceDrops,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _priceDrops = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Thông báo khác',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: SwitchListTile(
              title: const Text('Tin nhắn chat'),
              subtitle: const Text('Thông báo tin nhắn mới từ người bán', style: TextStyle(fontSize: 12)),
              value: _chatMessages,
              activeColor: const Color(0xFFEE4D2D),
              onChanged: (val) => setState(() => _chatMessages = val),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Kênh nhận thông báo',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Thông báo đẩy'),
                  subtitle: const Text('Nhận thông báo trên điện thoại', style: TextStyle(fontSize: 12)),
                  value: _pushNotifications,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                SwitchListTile(
                  title: const Text('Email'),
                  subtitle: const Text('Nhận thông báo qua email', style: TextStyle(fontSize: 12)),
                  value: _emailNotifications,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _emailNotifications = val),
                ),
                SwitchListTile(
                  title: const Text('SMS'),
                  subtitle: const Text('Nhận thông báo qua tin nhắn', style: TextStyle(fontSize: 12)),
                  value: _smsNotifications,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _smsNotifications = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}