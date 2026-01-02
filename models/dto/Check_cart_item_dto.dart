import 'package:project4/models/dto/shop_coupon_dto.dart';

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

  Map<String, dynamic> toJson() => {
        'cartItemIds': cartItemIds,
        'shopCoupons': shopCoupons.map((e) => e.toJson()).toList(),
        'methodPayment': methodPayment,
        'idAddress': idAddress,
        'token': token,
      };
}