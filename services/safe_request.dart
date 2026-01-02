import 'package:project4/services/auth_service.dart';
import 'package:project4/services/api_base.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, String>> _getAuthHeaders() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('access_token');

  if (token == null || token.isEmpty) {
    return {};
  }

  return {
    'Authorization': 'Bearer $token',
  };
}


Future<T> safeRequest<T>(
  Future<dynamic> Function(Map<String, String> headers) request,
) async {
  try {
    final headers = await _getAuthHeaders();
    final res = await request(headers);
    return res as T;
  } on ApiException catch (e) {
    if (e.statusCode == 401) {
    final refreshed = await AuthService().tryRefreshToken();

    if (!refreshed) {
      // ❌ refresh thất bại → logout
      await AuthService().logout();
      throw ApiException(
        statusCode: 401,
        message: 'Phiên đăng nhập đã hết hạn',
      );
    }

    // ✅ refresh OK → retry request
    final newHeaders = await _getAuthHeaders();
    return await request(newHeaders);
    }
    rethrow;
  }
}