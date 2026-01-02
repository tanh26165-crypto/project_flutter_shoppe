class CheckCartItem {
  final List<int> cartItemIds;
  final List<ShopCouponDto> shopCoupons;
  final String methodPayment;
  final String idAddress;
  final String token;

  CheckCartItem({
    required this.cartItemIds,
    required this.shopCoupons,
    required this.methodPayment,
    required this.idAddress,
    required this.token,
  });

  Map<String, dynamic> toJson() {
    return {
      'cartItemIds': cartItemIds,
      'shopCoupons': shopCoupons.map((e) => e.toJson()).toList(),
      'methodPayment': methodPayment,
      'idAddress': idAddress,
      'token': token,
    };
  }

  factory CheckCartItem.fromJson(Map<String, dynamic> json) {
    return CheckCartItem(
      cartItemIds: List<int>.from(json['cartItemIds'] as List? ?? []),
      shopCoupons: (json['shopCoupons'] as List?)
              ?.map((e) => ShopCouponDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      methodPayment: json['methodPayment'] as String? ?? 'COD',
      idAddress: json['idAddress'] as String? ?? '',
      token: json['token'] as String? ?? '',
    );
  }
}

class ShopCouponDto {
  final int shopId;
  final int? shopCouponId;
  final int? platformCouponId;
  final int? freeshipCouponId;

  ShopCouponDto({
    required this.shopId,
    this.shopCouponId,
    this.platformCouponId,
    this.freeshipCouponId,
  });

  Map<String, dynamic> toJson() {
    return {
      'shopId': shopId,
      'shopCouponId': shopCouponId,
      'platformCouponId': platformCouponId,
      'freeshipCouponId': freeshipCouponId,
    };
  }

  factory ShopCouponDto.fromJson(Map<String, dynamic> json) {
    return ShopCouponDto(
      shopId: json['shopId'] as int,
      shopCouponId: json['shopCouponId'] as int?,
      platformCouponId: json['platformCouponId'] as int?,
      freeshipCouponId: json['freeshipCouponId'] as int?,
    );
  }
}

class CartItemData {
  final int variantId;
  final int quantity;

  CartItemData({
    required this.variantId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'variantId': variantId,
      'quantity': quantity,
    };
  }

  factory CartItemData.fromJson(Map<String, dynamic> json) {
    return CartItemData(
      variantId: json['variantId'] as int,
      quantity: json['quantity'] as int,
    );
  }
}
