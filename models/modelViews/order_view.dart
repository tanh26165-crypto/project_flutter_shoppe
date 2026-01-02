import 'order_item_view.dart';
import 'order_discount_view.dart';

class OrderView {
  final String orderId;
  final int buyerId;
  final String buyerName;
  final int shopId;
  final String shopName;
  final DateTime orderDate;
  final double totalAmount;
  final int status;
  final String paymentMethod;
  final double shippingFee;
  final bool canRequestRefund;
  final List<OrderItemView> items;
  final List<OrderDiscountView> discounts;

  OrderView({
    required this.orderId,
    required this.buyerId,
    required this.buyerName,
    required this.shopId,
    required this.shopName,
    required this.orderDate,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.shippingFee,
    required this.canRequestRefund,
    required this.items,
    required this.discounts,
  });

  factory OrderView.fromJson(Map<String, dynamic> json) {
    return OrderView(
      orderId: json['orderId'],
      buyerId: json['buyerId'],
      buyerName: json['buyerName'],
      shopId: json['shopId'],
      shopName: json['shopName'],
      orderDate: DateTime.parse(json['orderDate']),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'],
      paymentMethod: json['paymentMethod'],
      shippingFee: (json['shippingFee'] as num?)?.toDouble() ?? 0,
      canRequestRefund: json['canRequestRefund'] ?? false,
      items: (json['items'] as List)
          .map((e) => OrderItemView.fromJson(e))
          .toList(),
      discounts: (json['discounts'] as List? ?? [])
          .map((e) => OrderDiscountView.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'shopId': shopId,
      'shopName': shopName,
      'orderDate': orderDate.toIso8601String(),
      'totalAmount': totalAmount,
      'status': status,
      'paymentMethod': paymentMethod,
      'shippingFee': shippingFee,
      'canRequestRefund': canRequestRefund,
      'items': items.map((e) => e.toJson()).toList(),
      'discounts': discounts.map((e) => e.toJson()).toList(),
    };
  }
}