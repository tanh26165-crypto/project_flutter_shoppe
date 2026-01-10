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
        title: const Text('Notification settings'),
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Order notifications',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Order updates'),
                  subtitle: const Text('Notifications about order status', style: TextStyle(fontSize: 12)),
                  value: _orderUpdates,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _orderUpdates = val),
                ),
                SwitchListTile(
                  title: const Text('Review reminders'),
                  subtitle: const Text('Remind to review purchased products', style: TextStyle(fontSize: 12)),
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
              'Promotion notifications',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Offers & Promotions'),
                  subtitle: const Text('Notifications about promotional programs', style: TextStyle(fontSize: 12)),
                  value: _promotions,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _promotions = val),
                ),
                SwitchListTile(
                  title: const Text('Price drops'),
                  subtitle: const Text('Notifications when favorite products go on sale', style: TextStyle(fontSize: 12)),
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
              'Other notifications',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: SwitchListTile(
              title: const Text('Chat messages'),
              subtitle: const Text('Notifications about new messages from sellers', style: TextStyle(fontSize: 12)),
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
              'Notification channels',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push notifications'),
                  subtitle: const Text('Receive notifications on your phone', style: TextStyle(fontSize: 12)),
                  value: _pushNotifications,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                SwitchListTile(
                  title: const Text('Email'),
                  subtitle: const Text('Receive notifications via email', style: TextStyle(fontSize: 12)),
                  value: _emailNotifications,
                  activeColor: const Color(0xFFEE4D2D),
                  onChanged: (val) => setState(() => _emailNotifications = val),
                ),
                SwitchListTile(
                  title: const Text('SMS'),
                  subtitle: const Text('Receive notifications via SMS', style: TextStyle(fontSize: 12)),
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