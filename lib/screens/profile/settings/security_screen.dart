import 'package:flutter/material.dart';
import 'package:project4/services/auth_service.dart';
import 'package:project4/services/security_service.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Security'),
      ),
      body: Container(
        color: Colors.white,
        child: ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showChangePasswordDialog(context),
        ),
      ),
    );
  }

  // ================= ĐỔI MẬT KHẨU =================

  void _showChangePasswordDialog(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final SecurityService securityService = SecurityService();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _passwordField(oldCtrl, 'Old password'),
            const SizedBox(height: 8),
            _passwordField(newCtrl, 'New password'),
            const SizedBox(height: 8),
            _passwordField(confirmCtrl, 'Confirm password'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEE4D2D),
            ),
            child: const Text('Confirm'),
            onPressed: () async {
              final oldPwd = oldCtrl.text.trim();
              final newPwd = newCtrl.text.trim();
              final confirmPwd = confirmCtrl.text.trim();

              if (oldPwd.isEmpty || newPwd.isEmpty || confirmPwd.isEmpty) {
                _showMsg(context, 'Please enter all information');
                return;
              }

              if (newPwd.length < 6) {
                _showMsg(context, 'New password must be at least 6 characters');
                return;
              }

              if (newPwd != confirmPwd) {
                _showMsg(context, 'Confirm password does not match');
                return;
              }

              try {
                await securityService.changePassword(
                  oldPassword: oldPwd,
                  newPassword: newPwd,
                  confirmPassword: confirmPwd, // ✅ thêm
                );

                Navigator.pop(context);
                _showMsg(
                  context,
                  'Change password successfully, please log in again',
                );

                await AuthService().logout();
              } catch (e) {
                _showMsg(context, e.toString());
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _passwordField(TextEditingController c, String label) {
    return TextField(
      controller: c,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  void _showMsg(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
