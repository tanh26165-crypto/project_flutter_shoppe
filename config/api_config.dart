import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // Private constructor để prevent instantiation
  ApiConfig._();

  // ==================== API URLs ====================
  
  // Production URL (sau khi deploy)
  static const String _productionUrl = 'https://your-backend.onrender.com';
  
  // Development URLs
  static const String _localhostUrl = 'http://localhost:8989';
  static const String _androidEmulatorUrl = 'http://10.0.2.2:8989';
  static const String _iosSimulatorUrl = 'http://localhost:8989';
  static const String _ngrokUrl = 'https://f2a282c28671.ngrok-free.app';

  // ==================== Base URL Logic ====================
  
  /// Get base URL based on platform and build mode
  static String get baseUrl {
    // Production mode - use production URL
    if (kReleaseMode) {
      return '$_productionUrl/api';
    }

    // Development mode - detect platform
    if (Platform.isAndroid) {
      // Android Emulator: use 10.0.2.2
      return '$_androidEmulatorUrl/api';
    } else if (Platform.isIOS) {
      // iOS Simulator: localhost works
      return '$_iosSimulatorUrl/api';
    }

    // Real device: use ngrok
    return '$_ngrokUrl/api';
  }

  /// Force use ngrok URL (useful for testing on real device)
  static String get ngrokUrl => '$_ngrokUrl/api';

  /// Force use localhost (useful for testing on emulator)
  static String get localUrl => '$_localhostUrl/api';

  // ==================== API Endpoints ====================
  
  // Auth endpoints
  static String get loginUrl => '$baseUrl/auth/login';
  static String get registerUrl => '$baseUrl/auth/register';
  
  // Cart endpoints
  static String get cartUrl => '$baseUrl/cart';
  static String get checkoutUrl => '$baseUrl/checkout';
  
  // Order endpoints
  static String get orderUrl => '$baseUrl/orders';
  static String get placeOrderUrl => '$baseUrl/orders/place';
  
  // Payment endpoints
  static String get vnpayReturnUrl => '$baseUrl/vnpay-return';

  // ==================== Timeout Settings ====================
  
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ==================== Debug ====================
  
  /// Print current configuration
  static void printConfig() {
    print('🔧 API Configuration:');
    print('   Platform: ${Platform.operatingSystem}');
    print('   Build Mode: ${kReleaseMode ? "Release" : "Debug"}');
    print('   Base URL: $baseUrl');
    print('   Timeout: $connectionTimeout');
  }

  // ==================== Environment Override ====================
  
  /// Override base URL for testing (useful in tests)
  static String? _overrideUrl;
  
  static void setOverrideUrl(String? url) {
    _overrideUrl = url;
  }
  
  static String get effectiveBaseUrl => _overrideUrl ?? baseUrl;
}