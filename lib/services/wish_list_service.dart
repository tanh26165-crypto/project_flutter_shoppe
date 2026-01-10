import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';

class WishListService {
  final ApiBase api = ApiBase();

  /// ================= GET WISHLIST =================
  /// GET /api/wishlist
  Future<Map<String, dynamic>> getWishlist() {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/wishlist',
        headers: headers,
      ),
    );
  }

  /// ================= ADD TO WISHLIST =================
  /// POST /api/wishlist/add?productId=
  Future<Map<String, dynamic>> addToWishlist(int productId) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.post(
        '/wishlist/add',
        params: {
          'productId': productId.toString(),
        },
        headers: headers,
      ),
    );
  }

  /// ================= REMOVE BY WISHLIST ID =================
  /// GET /api/wishlist/delete/{wishlistId}
  Future<Map<String, dynamic>> removeWishlistById(int wishlistId) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/wishlist/delete/$wishlistId',
        headers: headers,
      ),
    );
  }

  /// ================= REMOVE BY PRODUCT ID =================
  /// GET /api/wishlist/delete-product/{productId}
  Future<Map<String, dynamic>> removeWishlistByProduct(int productId) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.get(
        '/wishlist/delete-product/$productId',
        headers: headers,
      ),
    );
  }

  /// ================= UPDATE STATUS =================
  /// POST /api/wishlist/{wishlistId}/status
  Future<Map<String, dynamic>> updateWishlistStatus({
    required int wishlistId,
    required int status,
  }) {
    return safeRequest<Map<String, dynamic>>(
      (headers) => api.post(
        '/wishlist/$wishlistId/status',
        params: {
          'status': status.toString(),
        },
        headers: headers,
      ),
    );
  }
}