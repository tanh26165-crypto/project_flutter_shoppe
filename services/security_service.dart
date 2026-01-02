import 'package:project4/services/safe_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_base.dart';

class SecurityService {
  final ApiBase api = ApiBase();
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    return {
      'Authorization': 'Bearer $token',
    };
  }
  


  // 🔐 Đổi mật khẩu
  Future<void> changePassword({

    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {


    final body = {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };
    return await safeRequest<void>(
      (headers) => api.post('/account/changePassword', body: body, headers: headers),
    );

    
  }

  // 🔢 Đổi PIN
  // Future<void> changePin(String pin) async {
  //   final res = await api.post(
  //     '/account/change-pin',
  //     body: {'pin': pin},
  //   );

  //   if (res['success'] != true) {
  //     throw Exception(res['message'] ?? 'Đổi PIN thất bại');
  //   }
  // }

  // // 🔐 2FA
  // Future<bool> getTwoFactorStatus() async {
  //   final res = await api.get('/account/2fa');
  //   return res['data']['enabled'] == true;
  // }

  // Future<void> updateTwoFactor(bool enabled) async {
  //   final res = await api.post(
  //     '/account/2fa',
  //     body: {'enabled': enabled},
  //   );

  //   if (res['success'] != true) {
  //     throw Exception('Cập nhật 2FA thất bại');
  //   }
  // }
}