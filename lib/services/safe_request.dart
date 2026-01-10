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
  Future<dynamic> Function(Map<String, String> headers) request, {
  bool retried = false,
}) async {
  try {
    final headers = await _getAuthHeaders();
    final res = await request(headers);
    return res as T;
  } on ApiException catch (e) {
    if (e.statusCode == 401 && !retried) {
      final refreshed = await AuthService().tryRefreshToken();

      if (!refreshed) {
        await AuthService().logout();
        throw ApiException(
          statusCode: 401,
          message: 'The session has expired. Please log in again.',
        );
      }

      return safeRequest(
        request,
        retried: true,
      );
    }

    rethrow;
  }
}