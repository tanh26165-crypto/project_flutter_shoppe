import 'package:flutter/material.dart';
import 'package:project4/services/account_service.dart';
import '../profile/voucher_screen.dart';
import '../profile/favorites_screen.dart';
import '../profile/recently_viewed_screen.dart';
import '../profile/orders_screen.dart';
import '../profile/help_center_screen.dart';
import '../profile/settings_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final AuthService _authService = AuthService();
  final AccountService _accountService = AccountService();
  bool _isLoggedIn = false;

  String _userName = 'Tên người dùng';

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final isLogged = await _authService.isLoggedIn;
    setState(() {
      _isLoggedIn = isLogged;
    });
    if (isLogged) {
      final userInfo = await _accountService.getProfile();
      setState(() {
        _userName = userInfo.fullName;
      });
    }
  }

  Future<bool> _requireLogin(BuildContext context) async {
    final isLogged = await _authService.isLoggedIn;
    if (isLogged) return true;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );

    if (result == true) {
      await _checkLoginStatus();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đăng nhập thành công!')));
      }
      return true;
    }
    return false;
  }

  Future<void> _navigateWithAuth(BuildContext context, Widget screen) async {
    if (await _requireLogin(context)) {
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Tôi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              if (await _requireLogin(context)) {
                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // Header profile
          InkWell(
            onTap: () async {
              final isLogin = await _authService.isLoggedIn;
              if (isLogin) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              } else {
                await _requireLogin(context);
              }
            },
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.grey.shade300,
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLoggedIn ? _userName : 'Đăng nhập / Đăng ký',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isLoggedIn
                              ? 'Chỉnh sửa hồ sơ'
                              : 'Đăng nhập để trải nghiệm đầy đủ',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Đơn hàng - YÊU CẦU ĐĂNG NHẬP
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Đơn Mua',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Xem lịch sử mua hàng',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                    ],
                  ),
                  onTap: () =>
                      _navigateWithAuth(context, OrdersScreen(initialTab: 0)),
                ),
                const Divider(height: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildOrderStatus(
                      context,
                      Icons.payment,
                      'Chờ thanh toán',
                      orderTab: 1,
                    ),
                    _buildOrderStatus(
                      context,
                      Icons.inventory_2_outlined,
                      'Chờ lấy hàng',
                      orderTab: 2,
                    ),
                    _buildOrderStatus(
                      context,
                      Icons.local_shipping_outlined,
                      'Đang giao',
                      orderTab: 4,
                    ),
                    _buildOrderStatus(
                      context,
                      Icons.check_circle_outline,
                      'Đã giao',
                      orderTab: 5,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Tiện ích - TẤT CẢ YÊU CẦU ĐĂNG NHẬP
          Container(
            color: Colors.white,
            child: Column(
              children: [
                // _buildMenuItem(
                //   context,
                //   Icons.account_balance_wallet_outlined,
                //   'Ví Shopee',
                //   requireAuth: true,
                //   onTap: () => _navigateWithAuth(context, const WalletScreen()),
                // ),
                _buildMenuItem(
                  context,
                  Icons.local_offer_outlined,
                  'Kho Voucher',
                  requireAuth: true,
                  onTap: () =>
                      _navigateWithAuth(context, const VoucherScreen()),
                ),
                _buildMenuItem(
                  context,
                  Icons.favorite_outline,
                  'Đã Thích',
                  requireAuth: true,
                  onTap: () =>
                      _navigateWithAuth(context, const FavoritesScreen()),
                ),
                _buildMenuItem(
                  context,
                  Icons.visibility_outlined,
                  'Đã Xem Gần Đây',
                  requireAuth: true,
                  onTap: () =>
                      _navigateWithAuth(context, const RecentlyViewedScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Cài đặt - KHÔNG YÊU CẦU ĐĂNG NHẬP
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildMenuItem(
                  context,
                  Icons.help_outline,
                  'Trung Tâm Hỗ Trợ',
                  requireAuth: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HelpCenterScreen(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.privacy_tip_outlined,
                  'Chính Sách & Quy Định',
                  requireAuth: false,
                  onTap: () {
                    // TODO: Navigate to Policy screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Chính sách & Quy định (Coming soon)'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Logout button - CHỈ HIỆN KHI ĐÃ ĐĂNG NHẬP
          if (_isLoggedIn) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Đăng xuất'),
                      content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Hủy'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Đăng xuất',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await _authService.logout();
                    setState(() {
                      _isLoggedIn = false;
                      _userName = 'Tên người dùng';
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã đăng xuất thành công'),
                        ),
                      );
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildOrderStatus(
    BuildContext context,
    IconData icon,
    String label, {
    int orderTab = 0,
  }) {
    return InkWell(
      onTap: () async {
        if (await _requireLogin(context)) {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrdersScreen(initialTab: orderTab),
              ),
            );
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Stack(
              children: [
                Icon(icon, color: const Color(0xFFEE4D2D), size: 28),
                // Badge để hiển thị số đơn hàng (optional)
                if (!_isLoggedIn)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title, {
    required bool requireAuth,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade700),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (requireAuth && !_isLoggedIn)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Đăng nhập',
                style: TextStyle(fontSize: 10, color: Color(0xFFEE4D2D)),
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }
}
