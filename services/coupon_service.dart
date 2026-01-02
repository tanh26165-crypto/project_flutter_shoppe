


import '../models/coupon.dart';
import 'package:project4/services/api_base.dart';

class CouponService {
  final ApiBase _api;
  
  static final CouponService _instance = CouponService._internal(ApiBase());
  factory CouponService() => _instance;
  CouponService._internal(this._api);

  Future<List<Coupon>> getCouponShop(int idShop) async {
    final data = await _api.get("/cart/voucherShop/$idShop");

    List list = [];

    if (data is List) list = data;
    if (data is Map && data['coupons'] is List) list = data['coupons'];

    return list.map((e) => Coupon.fromJson(e)).toList();
  }

  Future<List<Coupon>> getCouponPlatForm() async {
    final data = await _api.get("/cart/voucherPlatform");

    List list = [];

    if (data is List) list = data;
    if (data is Map && data['coupons'] is List) list = data['coupons'];

    return list.map((e) => Coupon.fromJson(e)).toList();
  }
   Future<List<Coupon>> getCouponFreeship() async {
    final data = await _api.get("/cart/voucherFreeship");

    List list = [];

    if (data is List) list = data;
    if (data is Map && data['coupons'] is List) list = data['coupons'];

    return list.map((e) => Coupon.fromJson(e)).toList();
  }
}