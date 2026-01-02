import 'package:http/http.dart';
import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';

class RefundService {
    final ApiBase api;
   static final RefundService _instance = RefundService._internal(ApiBase());
  factory RefundService() => _instance;

  RefundService._internal(this.api);

  // 🟢 Upload yêu cầu hoàn tiền
  Future<Map<String, dynamic>> uploadRefund({
    required String orderId,
    required String items,
    required String reason,
    List<MultipartFile>? files,
  }) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.post(
        "/refund/upload",
        params: {
          'orderId': orderId,
          'items': items,
          'reason': reason,
        },
        files: files,
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Upload refund failed",
        );
      }

      return res;
    });
  }

  // 🟡 Lấy danh sách refund theo user
  Future<Map<String, dynamic>> listRefunds({int page = 1}) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.get(
        "/refund/list?page=$page",
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Fetch refund list failed",
        );
      }

      return res;
    });
  }

  // 🔵 Chi tiết đơn refund theo orderId
  Future<Map<String, dynamic>> getRefundDetail(String orderId) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.get(
        "/refund/$orderId",
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Fetch refund detail failed",
        );
      }

      return res;
    });
  }

  // 🔴 Hủy yêu cầu refund
  Future<Map<String, dynamic>> cancelRefund(int refundId) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.post(
        "/refund/cancel",
        params: {
          'refundId': refundId.toString(),
        },
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Cancel refund failed",
        );
      }

      return res;
    });
  }

  // 🟢 Người mua xác nhận trả hàng
  Future<Map<String, dynamic>> confirmReturn(int refundId) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.post(
        "/refund/confirm_return",
        params: {
          'refundId': refundId.toString(),
        },
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Confirm return failed",
        );
      }

      return res;
    });
  }

  // 🧮 Helper: chỉ dùng nội bộ để tính trạng thái
  int getStatusPercentage(String status) {
    switch (status) {
      case "PENDING":
      case "ESCALATED":
        return 10;
      case "SHOP_APPROVED":
      case "ADMIN_APPROVED":
        return 40;
      case "SHOP_REJECTED":
      case "ADMIN_REJECTED":
        return 40;
      case "WAITING_FOR_RETURN":
        return 60;
      case "RETURNING":
        return 70;
      case "RETURNED":
        return 80;
      case "PROCESSING_REFUND":
        return 90;
      case "REFUNDED":
        return 100;
      default:
        return 0;
    }
  }
}