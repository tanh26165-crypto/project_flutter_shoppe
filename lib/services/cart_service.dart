import 'dart:convert';
import 'package:project4/services/api_base.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/cart_item_view.dart';
import '../services/auth_service.dart';

class CartService {
  final ApiBase api;
  static const _localKey = 'local_cart_v1';
  static final CartService _instance = CartService._internal(ApiBase());
  factory CartService() => _instance;
  CartService._internal(this.api);
    
  // final ApiService _api = ApiService();

  /// Save pure CartItem list into local storage
  Future<void> _saveLocalCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = json.encode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_localKey, raw);
  }

  /// Add product to LOCAL cart when not logged in
  Future<void> addToLocalCart({
  required int variantId,
  int quantity = 1,
  }) async {
  final items = await getLocalRawItems();

  final index = items.indexWhere((e) => e.variantId == variantId);

  if (index >= 0) {
    items[index].quantity = quantity;
  } else {
    items.add(CartItem(variantId: variantId, quantity: quantity));
  }

  await _saveLocalCart(items);
}
Future<void> addCart({
  required int variantId,
  int quantity = 1,
}) async {
  final auth = AuthService();
  final islogin = await auth.isLoggedIn;
  if (!islogin) {
    return addToLocalCart(
      variantId: variantId,
      quantity: quantity,
    );
  }

  await addToRemoteCart(
    userId: await auth.userId ?? 0,
    variantId: variantId,
    quantity: quantity,
  );
}

  Future<void> clearLocalCart() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_localKey);
}

  Future<String?> getRawLocalJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localKey);
  }

  Future<List<CartItem>> getLocalRawItems() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_localKey);
  if (raw == null || raw.isEmpty) return [];

  try {
    final list = json.decode(raw) as List<dynamic>;
    return list
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    print("getLocalRawItems: decode fail: $e");
    return [];
  }
}

  Future<void> addToRemoteCart({
    required int userId,
    required int variantId,
    int quantity = 1,
  }) async {
    await addToCart(
      userId,
       variantId,
       quantity,
    );
  }

  Future<void> updateCartItem({
    required int variantId,
    int quantity = 1,
  }) async {
    final auth = AuthService();
    final islogin = await auth.isLoggedIn;
    final userId = await auth.userId ?? 0;
    if (!islogin) {
      return addToLocalCart(
        variantId: variantId,
        quantity: quantity,
      );
    }
    await updateItem(
      userId,
       variantId,
       quantity,
    );
  }

  Future<void> deleteLocalItem({required int variantId}) async {
    final items = await getLocalRawItems();
    items.removeWhere((e) => e.variantId == variantId);
    await _saveLocalCart(items);
  }

  Future<List<CartItemView>> getCartService() async {
    final auth = AuthService();
    final islogin = await auth.isLoggedIn;
    if (islogin) {
      final userId = await auth.userId ?? 0;
      return loadCart(userId: userId);
    } else {
      final localItems = await getLocalRawItems();
      final payload = localItems
        .map((i) => {
              "variantId": i.variantId,
              "quantity": i.quantity,
            })
        .toList();
      return await loadCart(jsonCart: json.encode(payload));
    }
  }



  Future<List<CartItemView>> loadCart({int userId = 0, String? jsonCart}) async {
    dynamic data;

    if (jsonCart != null) {
      data = await api.post("/cart/loadLocal", params: {"json": jsonCart});
    } else {
      data = await api.get('/cart/load/$userId');
    }

    return (data as List).map((e) => CartItemView.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> addToCart(int userId, int variantId, int qty) async {
    return await api.post("/cart/add", params: {
      "userId": "$userId",
      "variantId": "$variantId",
      "quantity": "$qty"
    });
  }

  Future<Map<String, dynamic>> updateItem(int userId, int variantId, int qty) async {
    return await api.put("/cart/update", params: {
      "userId": "$userId",
      "variantId": "$variantId",
      "quantity": "$qty"
    });
  }

  Future<Map<String, dynamic>> deleteItem(int userId, int variantId) async {
    return await api.delete("/cart/delete", params: {
      "userId": "$userId",
      "variantId": "$variantId",
    });
  }

  Future<List<CartItemView>> mergeCart(int userId, List<CartItem> localCart) async {
     final payload = localCart
        .map((i) => {
              "variantId": i.variantId,
              "quantity": i.quantity,
            })
        .toList();
    final data = await api.post("/cart/merge", params: {"userId": "$userId"}, body: 
      payload
);

    return (data as List).map((e) => CartItemView.fromJson(e)).toList();
  }
}
