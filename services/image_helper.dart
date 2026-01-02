import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

const String _defaultUploadsBase = 'http://172.30.32.1:8989/uploads';

/// Normalize image values from backend into an absolute URL.
///
/// Rules:
/// - If [image] is null or empty, return the base uploads URL.
/// - If [image] already starts with 'http' return it unchanged.
/// - Otherwise prefix with the uploads base (adds a slash if needed).
String normalizeImageUrl(String? image) {
  final trimmed = image?.trim() ?? '';
  // Use a sensible default image path
  final defaultImage = '$_defaultUploadsBase/noimage.png';
  if (trimmed.isEmpty) return _adjustForPlatform(defaultImage);
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) return _adjustForPlatform(trimmed);
  final combined = trimmed.startsWith('/') ? '$_defaultUploadsBase$trimmed' : '$_defaultUploadsBase/$trimmed';
  return _adjustForPlatform(combined);
}

String _adjustForPlatform(String url) {
  // On Android emulator 'localhost' should be accessed via 10.0.2.2
  if (!kIsWeb) {
    try {
      if (Platform.isAndroid && url.contains('localhost')) {
        return url.replaceAll('localhost', '172.30.32.1');
      }
    } catch (_) {
      // ignore platform detection failures
    }
  }
  return url;
}
