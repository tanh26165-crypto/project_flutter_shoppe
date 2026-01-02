import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';

class OrderService {
  final ApiBase api = ApiBase();

  /// Danh sách đơn hàng
  Future<Map<String, dynamic>> getOrders({
    required String status,
    required int page,
  }) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/orders/list',
        params: {
          'status': status,
          'page': page.toString(),
        },
        headers: headers,
      ),
    );
  }

  /// Chi tiết đơn hàng
  Future<Map<String, dynamic>> getOrderDetail(String orderId) {
    var rs = safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/orders/detail/$orderId',
        headers: headers,
      ),
    );
    print( '[OrderService] getOrderDetail response: $rs');

    return rs;
  }

  /// Tracking đơn hàng
  Future<Map<String, dynamic>> trackOrder(String orderId) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/orders/$orderId/tracking',
        headers: headers,
      ),
    );
  }
}