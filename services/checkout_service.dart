import 'package:project4/models/dto/check_cart_item.dart';
import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutService {
  final ApiBase api;
  static final CheckoutService _instance = CheckoutService._internal(ApiBase());
  factory CheckoutService() => _instance;
  CheckoutService._internal(this.api);

  /// Get authorization headers with access token
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    return {
      'Authorization': 'Bearer $token',
    };
  }

  /// Call POST /cart/checkout/{userId} to validate cart
  Future<Map<String, dynamic>> checkoutCart(
    int userId,
    CheckCartItem cartData,
  ) async {

    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.checkoutCart] Headers: $headers');
          print('[CheckoutService.checkoutCart] Sending: $cartData');
          final resp = await api.post(
            '/cart/checkout/$userId',
            body: cartData,
            headers: headers,
          );
          print('CheckoutService.checkoutCart: Success');
          return resp as Map<String, dynamic>;
        }
      );

    } catch (e) {
      print('CheckoutService.checkoutCart error: $e');
      rethrow;
    }
  }

  /// Call POST /checkout to get checkout data with addresses, coupons, etc
  /// Send validation data as JSON string body
  Future<Map<String, dynamic>> getCheckoutData(
    Map<String, dynamic> cartData,
  ) async {
    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.getCheckoutData] Headers: $headers');
          print('[CheckoutService.getCheckoutData] Sending: $cartData');
          final resp = await api.post(
            '/checkout',
            body: cartData,  // Send as Map
            headers: headers,
          );
          print('CheckoutService.getCheckoutData: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('[CheckoutService.getCheckoutData error] $e');
      rethrow;
    }
  }

  /// Call POST /checkout/placeOrder to place COD order
  /// Returns Map with either success or specific error codes
  Future<Map<String, dynamic>> placeOrder(
    CheckCartItem orderData,
  ) async {

      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.placeOrder] Headers: $headers');
          print('[CheckoutService.placeOrder] Sending: $orderData');
          final resp = await api.post(
            '/checkout/placeOrder',
            body: orderData,
            headers: headers,
          );
          print('CheckoutService.placeOrder: Success');
          return resp as Map<String, dynamic>;
        }
      );
    
  }

  /// Call POST /checkout/continue to get payment URL
  Future<Map<String, dynamic>> continuePayment(String orderId) async {
    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.continuePayment] Headers: $headers');
          print('[CheckoutService.continuePayment] orderId: $orderId');
          final resp = await api.post(
            '/checkout/continue',
            params: {'orderId': orderId},
            headers: headers,
          );
          print('CheckoutService.continuePayment: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('CheckoutService.continuePayment error: $e');
      rethrow;
    }
  }

  /// Call POST /checkout/cancel to cancel order
  Future<Map<String, dynamic>> cancelOrder(String orderId, String cancelReason) async {
    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.cancelOrder] Headers: $headers');
          print('[CheckoutService.cancelOrder] orderId: $orderId');
          final resp = await api.post(
            '/checkout/cancel',
            params: {'orderId': orderId, 'reason': cancelReason},
            headers: headers,
          );
          print('CheckoutService.cancelOrder: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('CheckoutService.cancelOrder error: $e');
      rethrow;
    }
  }

  /// Call POST /checkout/confirm to confirm order
  Future<Map<String, dynamic>> confirmOrder(String orderId) async {
    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.confirmOrder] Headers: $headers');
          print('[CheckoutService.confirmOrder] orderId: $orderId');
          final resp = await api.post(
            '/checkout/confirm',
            params: {'orderId': orderId},
            headers: headers,
          );
          print('CheckoutService.confirmOrder: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('CheckoutService.confirmOrder error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> reOrder(String orderId) async {
    try {
      return await safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.reorder] Headers: $headers');
          print('[CheckoutService.reorder] orderId: $orderId');
          final resp = await api.post(
            '/checkout/reorder',
            params: {'orderId': orderId},
            headers: headers,
          );
          print('CheckoutService.reorder: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('CheckoutService.reorder error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getShippingFee({
    required String addressId,
    required int shopId,
  }) async {
    try {
      return safeRequest<Map<String, dynamic>>(
        (headers) async {
          final authHeaders = await _getAuthHeaders();
          headers.addAll(authHeaders);
          print('[CheckoutService.getShippingFee] Headers: $headers');
          
          final resp = await api.post(
            '/checkout/shipping-fee',
            params: {
              'addressId': addressId,
              'shopId': shopId.toString(),
            },
            headers: headers,
          );
          print('CheckoutService.getShippingFee: Success');
          return resp as Map<String, dynamic>;
        }
      );
    } catch (e) {
      print('[CheckoutService] Error getting shipping fee: $e');
      return {
        'success': false,
        'fee': 30000, // fallback
        'message': 'Network error: $e',
      };
    }
  }

}
