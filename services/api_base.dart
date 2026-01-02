import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Custom exception to capture status code and message
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiBase {
  final String baseUrl;

  ApiBase({this.baseUrl = 'http://172.30.32.1:8989/api'});

  get url => this.baseUrl;

  Future<dynamic> get(
    String path, {
    Map<String, String>? params,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);
      final requestHeaders = {
        "Content-Type": "application/json; charset=utf-8",
        ...?headers,
      };
      print('[API] GET $path with params: $params');

      final resp = await http
          .get(uri, headers: requestHeaders)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () =>
                throw Exception('Request timeout after 30 seconds'),
          );

      final body = utf8.decode(resp.bodyBytes);
      print('[API] GET Response: ${resp.statusCode}');

      if (resp.statusCode == 200) {
        return json.decode(body);
      }

      throw ApiException(
        statusCode: resp.statusCode,
        message: body.length > 200 ? body.substring(0, 200) : body,
);
    } catch (e) {
      print('[API ERROR] GET $path: $e');
      rethrow;
    }
  }

  // Future<dynamic> post(
  //   String path, {
  //   Map<String, String>? params,
  //   dynamic body,
  //   Map<String, String>? headers,
  // }) async {
  //   try {
  //     final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);
  //     final requestHeaders = {
  //       "Content-Type": "application/json; charset=utf-8",
  //       ...?headers,
  //     };

  //     print('[API] POST $path');
  //     print('[API] URL: $uri');
  //     print('[API] Headers: $requestHeaders');
  //     if (body != null) {
  //       print('[API] Body: ${json.encode(body)}');
  //     }

  //     final resp = await http
  //         .post(
  //           uri,
  //           headers: requestHeaders,
  //           body: body != null ? json.encode(body) : null,
  //         )
  //         .timeout(
  //           const Duration(seconds: 30),
  //           onTimeout: () =>
  //               throw Exception('Request timeout after 30 seconds'),
  //         );

  //     final decoded = utf8.decode(resp.bodyBytes);
  //     print('[API] Response Status: ${resp.statusCode}');
  //     print('[API] Response Headers: ${resp.headers}');
  //     print(
  //       '[API] Response Body: ${decoded.length > 200 ? decoded.substring(0, 200) : decoded}',
  //     );

  //     if (resp.statusCode == 200 || resp.statusCode == 201) {
  //       return json.decode(decoded);
  //     }

  //     // Parse error message from response
  //     String errorMessage = 'Lỗi';
  //     try {
  //       final errorJson = json.decode(decoded);
  //       errorMessage = errorJson['message'] ?? 'Lỗi $path';
  //     } catch (_) {
  //       errorMessage = decoded.length > 100
  //           ? decoded.substring(0, 100)
  //           : decoded;
  //     }

  //     // Throw ApiException with status code
  //     throw ApiException(statusCode: resp.statusCode, message: errorMessage);
  //   } on http.ClientException catch (e) {
  //     print('[API ERROR] POST $path - Network Error: $e');
  //     throw Exception(
  //       'Network Error: ${e.message}. Vui lòng kiểm tra backend đang chạy tại $baseUrl',
  //     );
  //   } catch (e) {
  //     print('[API ERROR] POST $path: $e');
  //     rethrow;
  //   }
  // }

 

      // Parse and handle responseconvert data To properly handle multipart file uploads alongside other parameters, here's the full revised `post` method implementation:

Future<dynamic> post(
  String path, {
  Map<String, String>? params,
  dynamic body,
  Map<String, String>? headers,
  List<http.MultipartFile>? files, // Add support for file uploads
}) async {
  try {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);

    if (files != null && files.isNotEmpty) {
      // Multipart request handling
      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll({
          "Authorization": headers?["Authorization"] ?? "",
          ...headers ?? {},
        });

      if (body != null) {
        body.forEach((key, value) => request.fields[key] = value.toString());
      }

      // Attach files to request
      request.files.addAll(files);

      print('[API] POST Multipart $path');
      print('[API] URL: $uri');
      print('[API] Headers: ${request.headers}');
      print('[API] Fields: ${request.fields}');
      print('[API] Files: ${request.files.length} files attached');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final decoded = utf8.decode(response.bodyBytes);

      print('[API] Response Status: ${response.statusCode}');
      print('[API] Response Headers: ${response.headers}');
      print('[API] Response Body: ${decoded.length > 200 ? decoded.substring(0, 200) : decoded}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(decoded);
      }

      // Handle errors
      String errorMessage = 'Lỗi';
      try {
        final errorJson = json.decode(decoded);
        errorMessage = errorJson['message'] ?? 'Lỗi tải dữ liệu từ $path';
      } catch (_) {
        errorMessage = decoded.length > 100 ? decoded.substring(0, 100) : decoded;
      }

      throw ApiException(statusCode: response.statusCode, message: errorMessage);
    } else {
      // Default JSON request handling
      final requestHeaders = {
        "Content-Type": "application/json; charset=utf-8",
        ...?headers,
      };

      print('[API] POST $path');
      print('[API] URL: $uri');
      print('[API] Headers: $requestHeaders');
      if (body != null) {
        print('[API] Body: ${json.encode(body)}');
      }

      final resp = await http
          .post(
            uri,
            headers: requestHeaders,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Request timeout after 30 seconds'),
          );

      final decoded = utf8.decode(resp.bodyBytes);

      print('[API] Response Status: ${resp.statusCode}');
      print('[API] Response Headers: ${resp.headers}');
      print('[API] Response Body: ${decoded.length > 200 ? decoded.substring(0, 200) : decoded}');

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return json.decode(decoded);
      }

      // Handle errors
      String errorMessage = 'Error occurred';
      try {
        final errorJson = json.decode(decoded);
        errorMessage = errorJson['message'] ?? 'Error in $path';
      } catch (_) {
        errorMessage = decoded.length > 100 ? decoded.substring(0, 100) : decoded;
      }

      throw ApiException(statusCode: resp.statusCode, message: errorMessage);
    }
  } on http.ClientException catch (e) {
    print('[API ERROR] POST $path - Network Error: $e');
    throw Exception(
      'Network Error: ${e.message}. Please check if the backend is running at $baseUrl',
    );
  } catch (e) {
    print('[API ERROR] POST $path: $e');
    rethrow;
  }
}

  Future<dynamic> put(
    String path, {
    Map<String, String>? params,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);
    final requestHeaders = {
      "Content-Type": "application/json; charset=utf-8",
      ...?headers,
    };
    final resp = await http.put(uri, headers: requestHeaders);

    final body = utf8.decode(resp.bodyBytes);

    if (resp.statusCode == 200) {
      return json.decode(body);
    }

    throw ApiException(
  statusCode: resp.statusCode,
  message: body,
);
  }

  Future<dynamic> delete(
    String path, {
    Map<String, String>? params,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);
    final requestHeaders = {
      "Content-Type": "application/json; charset=utf-8",
      ...?headers,
    };
    final resp = await http.delete(uri, headers: requestHeaders);

    final body = utf8.decode(resp.bodyBytes);

    if (resp.statusCode == 200) {
      return json.decode(body);
    }

    throw ApiException(
  statusCode: resp.statusCode,
  message: body,
);
  }

  Future<dynamic> upload(
    String path, {
    required File file,
    required String fileKey,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = http.MultipartRequest('POST', uri);

    if (headers != null) {
      request.headers.addAll(headers);
    }

    request.files.add(await http.MultipartFile.fromPath(fileKey, file.path));

    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    final data = json.decode(respStr);

    if (response.statusCode >= 400) {
  throw ApiException(
    statusCode: response.statusCode,
    message: data['message'] ?? 'Upload thất bại',
  );
}

    return data;
  }
}
