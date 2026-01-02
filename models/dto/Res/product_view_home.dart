class ProductViewHome {
  final int id;
  final String name;
  final String image;
  final int shopId;
  final int categoryId;
  final double originalPrice;
  final double displayPrice;
  final bool isFlashSale;
  final int maxDiscountPercent;

  ProductViewHome({
    required this.id,
    required this.name,
    required this.image,
    required this.shopId,
    required this.categoryId,
    required this.originalPrice,
    required this.displayPrice,
    required this.isFlashSale,
    required this.maxDiscountPercent,
  });

  // Parse từ JSON (ProductViewHome)
  factory ProductViewHome.fromJson(Map<String, dynamic> json) {
    return ProductViewHome(
      id: json['productId'] ?? 0,
      name: json['productName'] ?? '',
      image: json['image'] ?? '',
      shopId: json['shopID'] ?? 0,
      categoryId: json['categoryID'] ?? 0,
      originalPrice: (json['originalPrice'] ?? 0).toDouble(),
      displayPrice: (json['displayPrice'] ?? 0).toDouble(),
      isFlashSale: json['isFlashSale'] ?? false,
      maxDiscountPercent: json['__maxDiscountPercent__'] ?? 0,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': id,
      'productName': name,
      'image': image,
      'shopID': shopId,
      'categoryID': categoryId,
      'originalPrice': originalPrice,
      'displayPrice': displayPrice,
      'isFlashSale': isFlashSale,
      '__maxDiscountPercent__': maxDiscountPercent,
    };
  }

  // Tính % giảm giá
  int get discountPercent {
    if (originalPrice <= 0) return maxDiscountPercent;
    return ((originalPrice - displayPrice) / originalPrice * 100).round();
  }

  // Giá đã format
  String get formattedDisplayPrice {
    return '${displayPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}₫';
  }

  String get formattedOriginalPrice {
    return '${originalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}₫';
  }
}