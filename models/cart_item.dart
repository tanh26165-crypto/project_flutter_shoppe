class CartItem {
  final int? cartItemId;
  final int? cartId;
  final int variantId;
  int? quantity;

  CartItem({ this.cartItemId, this.cartId, required this.variantId, this.quantity = 1});

//   factory CartItem({
//   int cartItemId = 0,
//   int cartId = 0,
//   int quantity = 1,
//   int variantId = 0,
// }) {
//   return CartItem(
//     cartItemId: cartItemId,
//     cartId: cartId,
//     variantId: variantId,
//     quantity: quantity,
//   );
// }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: json['cartItemId'] ?? 0,
      cartId: json['cartId'] ?? 0,
      variantId: json['variantId'] ?? 0,
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'cartItemId': cartItemId,
        'cartId': cartId,
        'variantId': variantId,
        'quantity': quantity,
      };
}
