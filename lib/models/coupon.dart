class Coupon {
  int? couponId;
  String? code;
  String? couponType;       // PLATFORM / SHOP
  String? discountType;     // PERCENT / AMOUNT
  double? discountValue;
  double? maxDiscount;      // optional
  double? minOrderAmount;
  DateTime? startDate;
  DateTime? endDate;
  int? usageLimit;
  int? usedCount;
  int? shopId;              // null nếu platform coupon
  int? status;

  Coupon({
    this.couponId,
    this.code,
    this.couponType,
    this.discountType,
    this.discountValue,
    this.maxDiscount,
    this.minOrderAmount,
    this.startDate,
    this.endDate,
    this.usageLimit,
    this.usedCount,
    this.shopId,
    this.status,
  });

  // ----------- FROM JSON -----------
  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      couponId: json['couponId'],
      code: json['code'],
      couponType: json['couponType'],
      discountType: json['discountType'],
      discountValue: (json['discountValue'] as num?)?.toDouble(),
      maxDiscount: (json['maxDiscount'] as num?)?.toDouble(),
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble(),
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      usageLimit: json['usageLimit'],
      usedCount: json['usedCount'],
      shopId: json['shopId'],
      status: json['status'],
    );
  }

  // ----------- TO JSON -----------
  Map<String, dynamic> toJson() {
    return {
      'couponId': couponId,
      'code': code,
      'couponType': couponType,
      'discountType': discountType,
      'discountValue': discountValue,
      'maxDiscount': maxDiscount,
      'minOrderAmount': minOrderAmount,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'usageLimit': usageLimit,
      'usedCount': usedCount,
      'shopId': shopId,
      'status': status,
    };
  }

  factory Coupon.empty() => Coupon(
    couponId: 0,
    code: '',
    discountType: 'AMOUNT',
    discountValue: 0.0,
    maxDiscount: 0.0,
    minOrderAmount: 0.0,
  );
}