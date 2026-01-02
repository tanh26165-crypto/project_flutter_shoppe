class ShopCouponDto {
  int? shopId;
  int? shopCouponId;
  int? platformCouponId;
  int? freeshipCouponId;

  ShopCouponDto({
    this.shopId,
    this.shopCouponId,
    this.platformCouponId,
    this.freeshipCouponId,
  });

  // From JSON
  factory ShopCouponDto.fromJson(Map<String, dynamic> json) {
    return ShopCouponDto(
      shopId: json['shopId'],
      shopCouponId: json['shopCouponId'],
      platformCouponId: json['platformCouponId'],
      freeshipCouponId: json['freeshipCouponId'],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'shopId': shopId,
      'shopCouponId': shopCouponId,
      'platformCouponId': platformCouponId,
      'freeshipCouponId': freeshipCouponId,
    };
  }
}