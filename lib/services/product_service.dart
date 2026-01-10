
import 'package:project4/models/dto/Res/product_view_home.dart';
import 'package:project4/services/api_base.dart';
import 'package:project4/services/auth_service.dart';

import '../models/product.dart';

class ProductService  {
  final ApiBase api;
   final auth = AuthService();
  
   static final ProductService _instance = ProductService._internal(ApiBase());
  factory ProductService() => _instance;

  ProductService._internal(this.api);

  // Future<List<Product>> fetchProducts() async {
  //   final data = await api.get("/home/products");

  //   List list = [];

  //   if (data is List) list = data;
  //   if (data is Map && data['products'] is List) list = data['products'];
  //   if (data is Map && data['bestSellers'] is List) list = data['bestSellers'];

  //   return list.map((e) => Product.fromJson(e)).toList();
  // }

  Future<Map<String, dynamic>> fetchProductDetails(int id) async {
     final userId = await auth.userId ?? 0; 
    return await api.get("/products/$id", params: {
      'userId': userId.toString(),
    });
  }

  // Fetch products với pagination
  Future<Map<String, dynamic>> fetchProductsWithPagination({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.get(
        "/home/products",
        params: {
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        },
      );

      final productsJson = response['products'] as List? ?? [];
        final products = productsJson
            .map((json) => ProductViewHome.fromJson(json))
            .toList();

        return {
          'products': products,
          'totalRows': response['totalRows'] ?? 0,
          'totalPages': response['totalPages'] ?? 1,
          'page': response['page'] ?? page,
        };

    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  // Fetch products (backward compatible)
  Future<List<Product>> fetchProducts({String query = ''}) async {
    final result = await fetchProductsWithPagination(
      page: 1,
      pageSize: 10,
    );
    return result['products'] ?? [];
  }
}