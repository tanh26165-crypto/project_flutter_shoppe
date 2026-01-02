import '../services/image_helper.dart';

class ProductVariant {
  final int variantId;
  final int productId;
  final String variantName; // e.g., "Mau sắc: Trắng / Size: L"
  final String image;
  final double price;
  final int stockQuantity;
  final bool status;
  final String? sku;

  ProductVariant({
    required this.variantId,
    required this.productId,
    required this.variantName,
    required this.image,
    required this.price,
    required this.stockQuantity,
    required this.status,
    this.sku,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    final String rawImage = (json['image'] as String?) ?? 'noimage.png';
    return ProductVariant(
      variantId: json['variantId'] ?? 0,
      productId: json['productId'] ?? 0,
      variantName: json['varianName'] ?? json['variantName'] ?? '',
      
      image: normalizeImageUrl(rawImage),
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      stockQuantity: json['stockQuantity'] ?? 0,
      status: json['status'] ?? true,
      sku: json['sku'] as String?,
    );
  }
}
