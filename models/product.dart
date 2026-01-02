
import '../services/image_helper.dart';

class Product {
  // Generic/common fields
  final int id; // canonical id (maps to 'id' or 'productId')
  final String name; // maps to 'title' or 'productName'
  final String description;
  final double? price; // optional - some backends may not provide
  final String image;

  // Backend-specific / extra fields
  final int? shopId;
  final int? categoryId;
  final String? productOption;
  final int? status;
  final String? categoryName;
  final String? shopName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    this.price,
    required this.image,
    this.shopId,
    this.categoryId,
    this.productOption,
    this.status,
    this.categoryName,
    this.shopName,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory that can handle multiple JSON shapes (fakestore, or custom API)
  factory Product.fromJson(Map<String, dynamic> json) {
    // Helpers
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    // Determine id and name using multiple possible keys
    final int id = json['productId'] != null
        ? parseInt(json['productId'])
        : (json['id'] != null ? parseInt(json['id']) : 0);

    final String name = (json['productName'] as String?) ?? (json['title'] as String?) ?? '';

    final String description = (json['description'] as String?) ?? '';

    final double? price = parseDouble(json['price'] ?? json['productPrice']);

    final String rawImage = (json['image'] as String?) ?? (json['thumbnail'] as String?) ?? 'noimage.png';
    final String image = normalizeImageUrl(rawImage);

    final int? shopId = json.containsKey('shopId') ? parseInt(json['shopId']) : null;
    final int? categoryId = json.containsKey('categoryId') ? parseInt(json['categoryId']) : null;
    final String? productOption = json['productOption'] as String?;
    final int? status = json.containsKey('status') ? parseInt(json['status']) : null;
    final String? categoryName = json['categoryName'] as String?;
    final String? shopName = json['shopName'] as String?;
    final DateTime? createdAt = parseDate(json['createdAt']);
    final DateTime? updatedAt = parseDate(json['updatedAt']);

    return Product(
      id: id,
      name: name,
      description: description,
      price: price,
      image: image,
      shopId: shopId,
      categoryId: categoryId,
      productOption: productOption,
      status: status,
      categoryName: categoryName,
      shopName: shopName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
