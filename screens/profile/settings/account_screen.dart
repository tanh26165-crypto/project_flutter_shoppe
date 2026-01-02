import 'package:flutter/material.dart';
import 'package:project4/screens/auth/login_screen.dart';
import 'package:project4/services/account_service.dart';
import 'package:project4/services/auth_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  final AccountService _accountService = AccountService();

  bool _loading = true;
  bool _isLoggedIn = false;

  String _phone = '';
  String _email = '';
  String _address = 'Chưa cập nhật';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final logged = await _authService.isLoggedIn;

    if (!logged) {
      _goLogin();
      return;
    }

    setState(() => _isLoggedIn = true);
    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = await _accountService.getProfile();

      setState(() {
        _phone = user.phoneNumber ?? '';
        _email = user.email;
        _address = user.addresses?.isNotEmpty == true
            ? 'Đã cập nhật'
            : 'Chưa cập nhật';
        _loading = false;
      });
    } catch (e) {
      _loading = false;
      _showError('Không thể tải dữ liệu');
    }
  }

  void _goLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Tài khoản'),
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildInfoItem('Số điện thoại', _phone),
                _buildInfoItem('Email', _email),
                _buildInfoItem('Địa chỉ', _address),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildActionItem(Icons.link, 'Liên kết tài khoản', 'Facebook, Google'),
                _buildActionItem(Icons.credit_card, 'Phương thức thanh toán', 'Coming soon'),
                _buildActionItem(Icons.location_on_outlined, 'Địa chỉ nhận hàng', 'Quản lý'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            child: _buildDeleteAccount(),
          ),
        ],
      ),
    );
  }
  Widget _buildInfoItem(String label, String value) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.grey)),
      trailing: Text(
        value.isEmpty ? 'Chưa cập nhật' : value,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade700),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title (Coming soon)')),
        );
      },
    );
  }
  Widget _buildDeleteAccount() {
    return ListTile(
      leading: const Icon(Icons.delete_outline, color: Colors.red),
      title: const Text('Xóa tài khoản', style: TextStyle(color: Colors.red)),
      onTap: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Xóa tài khoản'),
            content: const Text(
              'Bạn có chắc chắn muốn xóa tài khoản? Hành động này không thể hoàn tác.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );

        if (confirm == true) {
          // TODO: gọi API xóa tài khoản
          await _authService.logout();

          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
          );
        }
      },
    );
  }
}