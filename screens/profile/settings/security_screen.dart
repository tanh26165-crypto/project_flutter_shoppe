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
        title: const Text('Bảo mật'),
      ),
      body: Container(
        color: Colors.white,
        child: ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Đổi mật khẩu'),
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
        title: const Text('Đổi mật khẩu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _passwordField(oldCtrl, 'Mật khẩu cũ'),
            const SizedBox(height: 8),
            _passwordField(newCtrl, 'Mật khẩu mới'),
            const SizedBox(height: 8),
            _passwordField(confirmCtrl, 'Xác nhận mật khẩu'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEE4D2D),
            ),
            child: const Text('Xác nhận'),
            onPressed: () async {
              final oldPwd = oldCtrl.text.trim();
              final newPwd = newCtrl.text.trim();
              final confirmPwd = confirmCtrl.text.trim();

              if (oldPwd.isEmpty || newPwd.isEmpty || confirmPwd.isEmpty) {
                _showMsg(context, 'Vui lòng nhập đầy đủ thông tin');
                return;
              }

              if (newPwd.length < 6) {
                _showMsg(context, 'Mật khẩu mới phải ít nhất 6 ký tự');
                return;
              }

              if (newPwd != confirmPwd) {
                _showMsg(context, 'Mật khẩu xác nhận không khớp');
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
                  'Đổi mật khẩu thành công, vui lòng đăng nhập lại',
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
