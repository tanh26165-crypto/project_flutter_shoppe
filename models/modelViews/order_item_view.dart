class OrderItemView {
  final int orderItemId;
  final String orderId;
  final int productVariantId;
  final String productVariantName;
  final String? productVariantImage;
  final int quantity;
  final double unitPrice;
  final double subtotal;
  final double finalPrice;
  final double unitFinalPrice;

  OrderItemView({
    required this.orderItemId,
    required this.orderId,
    required this.productVariantId,
    required this.productVariantName,
    this.productVariantImage,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    required this.finalPrice,
    required this.unitFinalPrice,
  });

  factory OrderItemView.fromJson(Map<String, dynamic> json) {
    return OrderItemView(
      orderItemId: json['orderItemId'],
      orderId: json['orderId'],
      productVariantId: json['productVariantId'],
      productVariantName: json['productVariantName'],
      productVariantImage: json['productVariantImage'],
      quantity: json['quantity'],
      unitPrice: (json['unitPrice'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      finalPrice: (json['finalPrice'] as num).toDouble(),
      unitFinalPrice: (json['unitFinalPrice'] as num).toDouble(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'orderItemId': orderItemId,
      'orderId': orderId,
      'productVariantId': productVariantId,
      'productVariantName': productVariantName,
      'productVariantImage': productVariantImage,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'subtotal': subtotal,
      'finalPrice': finalPrice,
      'unitFinalPrice': unitFinalPrice,
    };
  }
}