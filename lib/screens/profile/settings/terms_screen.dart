import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Terms of Service'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Terms of Service',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Effective from: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 24),
          _buildSection(
            '1. Accepting Terms',
            'By accessing and using this application, you agree to comply with the terms and conditions of use set forth below.',
          ),
          _buildSection(
            '2. User Accounts',
            'You are responsible for maintaining the security of your account and password. You agree to be responsible for all activities that occur under your account.',
          ),
          _buildSection(
            '3. User Obligations',
            '• Buyers commit to paying the full amount for orders\n• Sellers commit to delivering products as described\n• All disputes will be resolved according to Shopee\'s policies\n• Shopee has the right to cancel orders that violate regulations',
          ),
          _buildSection(
            '4. User Content',
            'You are responsible for the content you upload to the platform. Content must not violate laws, be offensive, or infringe upon others\' rights.',
          ),
          _buildSection(
            '5. Return Policy',
            'Products can be returned within 7 days if:\n• Product has manufacturing defects\n• Product does not match description\n• Product is damaged during shipping',
          ),
          _buildSection(
            '6. Limitation of Liability',
            'Shopee is not liable for:\n• Product quality of sellers\n• Disputes between buyers and sellers\n• Indirect damages from using the service',
          ),
          _buildSection(
            '7. Changes to Terms',
            'We reserve the right to change these terms at any time. Changes will take effect immediately upon being posted on the application.',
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