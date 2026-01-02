class CartItemView {
  final int cartItemId;
  final int cartId;
  int quantity;
  final int? variantId;
  final int? categoryId;
  final int? productId;
  final String productName;
  final String variantName;
  final String sku;
  final String imageVariant;
  final double price;
  final int shopId;
  final String shopName;
  final int? remaining;
  final int? flashSaleItemId;
  final int? flashSaleId;
  final double? flashSalePrice;
  final int? discountPercent;
  final int? availableQty;

  CartItemView({
    required this.cartItemId,
    required this.cartId,
    required this.quantity,
    this.variantId,
    this.categoryId,
    this.productId,
    required this.productName,
    required this.variantName,
    required this.sku,
    required this.imageVariant,
    required this.price,
    required this.shopId,
    required this.shopName,
    this.remaining,
    this.flashSaleItemId,
    this.flashSaleId,
    this.flashSalePrice,
    this.discountPercent,
    this.availableQty,
  });

  factory CartItemView.fromJson(Map<String, dynamic> json) {
    return CartItemView(
      cartItemId: json['cartItemId'] ?? 0,
      cartId: json['cartId'] ?? 0,
      quantity: json['quantity'] ?? 1,
      variantId: json['variantId'] as int?,
      categoryId: json['categoryId'] as int?,
      productId: json['productId'] as int?,
      productName: json['productName'] ?? '',
      variantName: json['variantName'] ?? '',
      sku: json['SKU'] ?? json['sku'] ?? '',
      imageVariant: json['imageVariant'] ?? '',
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      shopId: json['shopId'] ?? 0,
      shopName: json['shopName'] ?? '',
      remaining: json['remaining'] as int?,
      flashSaleItemId: json['flashSaleItemId'] as int?,
      flashSaleId: json['flashSaleId'] as int?,
      flashSalePrice: json['flashSalePrice'] is num ? (json['flashSalePrice'] as num).toDouble() : null,
      discountPercent: json['discountPercent'] as int?,
      availableQty: json['availableQty'] as int?,
    );
  }
}
