import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Privacy Policy'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Privacy Policy',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Last updated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 24),
          _buildSection(
            '1. Collect information',
            'We collect your personal information including name, phone number, email address and shipping address when you register an account and use our services.',
          ),
          _buildSection(
            '2. Use of information',
            'Your information is used for:\n• Processing orders and deliveries\n• Improving user experience\n• Sending order and promotional notifications\n• Customer support',
          ),
          _buildSection(
            '3. Protection of information',
            'We commit to protecting your personal information using advanced security measures. Your information is encrypted and stored securely.',
          ),
          _buildSection(
            '4. Sharing information',
            'We do not share your personal information with third parties, except when required by law or necessary to complete an order.',
          ),
          _buildSection(
            '5. Your rights',
            'You have the right to access, edit, or delete your personal information at any time through your account settings.',
          ),
          _buildSection(
            '6. Contact',
            'If you have any questions about this privacy policy, please contact us via email: privacy@shopee.vn',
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
        title: const Text('Terms of service'),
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
            '1. Acceptance of terms',
            'By accessing and using this application, you agree to comply with the terms and conditions of use set forth below.',
          ),
          _buildSection(
            '2. User accounts',
            'You are responsible for maintaining the security of your account and password. You agree to be responsible for all activities that occur under your account.',
          ),
          _buildSection(
            '3. Terms of sale ',
            '• The buyer commits to full payment for the order\n• The seller commits to delivering goods as described\n• Any disputes will be resolved according to Shopee\'s policies\n• Shopee has the right to cancel orders that violate the rules',
          ),
          _buildSection(
            '4. User content',
            'You are responsible for the content you upload to the platform. Content must not violate laws, be offensive, or infringe upon others\' rights.',
          ),
          _buildSection(
            '5. Return Policy',
            'Products can be returned within 7 days if:\n• Product has manufacturing defects\n• Product does not match description\n• Product is damaged during shipping',
          ),
          _buildSection(
            '6. Limitation of liability',
            'Shopee is not liable for:\n• Product quality from sellers\n• Disputes between buyers and sellers\n• Indirect damages from using the service',
          ),
          _buildSection(
            '7. Changes to terms',
            'We reserve the right to modify these terms at any time. Changes will take effect immediately upon being posted on the application.',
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