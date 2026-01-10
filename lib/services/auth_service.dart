

import 'package:project4/models/dto/Res/auth_response_dto.dart';
import 'package:project4/services/device_id_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project4/services/api_base.dart';

class AuthService {
  final ApiBase api;
  static final AuthService _instance = AuthService._internal(ApiBase());
  factory AuthService() => _instance;
  AuthService._internal(this.api);

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kUserId = 'user_id';
  static const _kDeviceId = 'device_id';

  Future<bool> get isLoggedIn async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString(_kAccess);
  final userId = prefs.getInt(_kUserId);
  return token != null && userId != null;
}

  Future<int?> get userId async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kUserId);
  }
  Future<String?> get deviceId async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kDeviceId);
  }

  Future<void> saveAuth(Map<String, dynamic> data, String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    if (data.containsKey('accessToken')) {
      await prefs.setString(_kAccess, data['accessToken'] as String);
    }
    if (data.containsKey('refreshToken')) {
      await prefs.setString(_kRefresh, data['refreshToken'] as String);
    }
    if (data.containsKey('userId')) {
      await prefs.setInt(_kUserId, (data['userId'] as num).toInt());
    }
    if(deviceId != "") {
      await prefs.setString(_kDeviceId, deviceId);
    }

  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccess);
    await prefs.remove(_kRefresh);
    await prefs.remove(_kUserId);
    await prefs.remove(_kDeviceId);
  }

  /// Login with email and password
  Future<bool> login(String email, String password, {String? deviceId, String? deviceType}) async {
    try {
      deviceId = deviceId ?? await DeviceIdService.getDeviceId();
      final body = {
        'email': email,
        'password': password,
        'deviceId': deviceId,
        'deviceType': deviceType ?? 'Android'
      };
      final resp = await _loginApi(body);
      final authDto = AuthResponseDto.fromJson(resp);
      await saveAuth(authDto.toJson(), deviceId);
      return true;
    } catch (e) {
      print('AuthService.login error: $e');
      return false;
    }
  }

  /// Register with email and password
  Future<bool> register(String email, String password) async {
    try {
      final data = {'email': email, 'password': password};
      final resp = await _registerApi(data);
      return resp.isNotEmpty;
    } catch (e) {
      print('AuthService.register error: $e');
      return false;
    }
  }

  /// Logout
  Future<bool> logout() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_kRefresh);
    final dId = await deviceId;

    if (refreshToken != null && dId != null) {
      await _logoutApi({
        'deviceId': dId,
        'refreshToken': refreshToken,
        'userId': await userId ?? 0,
      });
    }

    await clear(); // ✅ luôn clear local
    return true;
  } catch (e) {
    await clear(); // ✅ fail API vẫn clear
    return true;
  }
}

  /// Internal: API call for login
  Future<Map<String, dynamic>> _loginApi(Map<String, dynamic> body) async {
    final resp = await api.post('/auth/login', body: body);
    return resp as Map<String, dynamic>;
  }

  /// Internal: API call for register
  Future<Map<String, dynamic>> _registerApi(Map<String, dynamic> body) async {
    final resp = await api.post('/auth/register', body: body);
    return resp as Map<String, dynamic>;
  }

  /// Internal: API call for refresh token
  Future<Map<String, dynamic>> _refreshTokenApi(String refreshToken) async {
    final resp = await api.post('/auth/refresh',
        body: {'refreshToken': refreshToken});
    return resp as Map<String, dynamic>;
  }

  /// Internal: API call for logout
  Future<Map<String, dynamic>> _logoutApi(Map<String, dynamic> body) async {
    final resp = await api.post('/auth/logout', body: body);
    return resp as Map<String, dynamic>;
  }

  /// Public: Refresh token
  Future<bool> refreshTokenPublic(String refreshToken) async {
    try {
      final resp = await _refreshTokenApi(refreshToken);
      final authDto = AuthResponseDto.fromJson(resp);
      await saveAuth(authDto.toJson(), await deviceId ?? "");
      return true;
    } catch (e) {
      print('AuthService.refreshTokenPublic error: $e');
      return false;
    }
  }

  Future<bool> tryRefreshToken() async {
  final prefs = await SharedPreferences.getInstance();
  final refreshToken = prefs.getString(_kRefresh);

  if (refreshToken == null) return false;

  try {
    final resp = await _refreshTokenApi(refreshToken);
    if(resp['success'] != true) {
      return false;
    }

    final authDto = AuthResponseDto.fromJson(resp['data'] ?? {});
    await saveAuth(authDto.toJson(), await deviceId ?? "");
    return true;
  } catch (e) {
    return false;
  }
}
}
