class OrderDiscountView {
  final int orderDiscountId;
  final String couponCode;
  final String discountType;
  final String couponType;
  final String description;
  final double discountValue;

  OrderDiscountView({
    required this.orderDiscountId,
    required this.couponCode,
    required this.discountType,
    required this.couponType,
    required this.description,
    required this.discountValue,
  });

  factory OrderDiscountView.fromJson(Map<String, dynamic> json) {
    return OrderDiscountView(
      orderDiscountId: json['orderDiscountId'],
      couponCode: json['couponCode'],
      discountType: json['discountType'],
      couponType: json['couponType'],
      description: json['description'],
      discountValue: (json['discountValue'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderDiscountId': orderDiscountId,
      'couponCode': couponCode,
      'discountType': discountType,
      'couponType': couponType,
      'description': description,
      'discountValue': discountValue,
    };
  }
}