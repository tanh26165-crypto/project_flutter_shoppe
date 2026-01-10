import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project4/models/dto/check_cart_item.dart';
import 'package:project4/models/cart_item_view.dart';
import 'package:project4/models/coupon.dart';
import 'package:project4/screens/payment/webview_flutter.dart';
import 'package:project4/services/address_service.dart';
import 'package:project4/services/api_base.dart';
import 'package:project4/services/checkout_service.dart';
import 'package:intl/intl.dart';
import 'package:project4/services/image_helper.dart';
import 'package:project4/widgets/address_management.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItemView> items;
  final Map<String, dynamic> checkoutData;
  final int userId;

  const CheckoutScreen({
    Key? key,
    required this.items,
    required this.checkoutData,
    required this.userId,
  }) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class ShopVoucherSelection {
  int? shopCouponId;
  int? platformCouponId;
  int? freeshipCouponId;

  ShopVoucherSelection({
    this.shopCouponId,
    this.platformCouponId,
    this.freeshipCouponId,
  });
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late CheckoutService _checkoutService;
  String _selectedPaymentMethod = 'COD';
  bool _isProcessing = false;
  bool _isLoadingShippingFee = false;
  Map<int, bool> _expandedShops = {};
  Map<int, ShopVoucherSelection> _selectedVouchers = {};
  Map<String, dynamic>? _selectedAddress;

  // Cache coupons by shop
  Map<int, List<Coupon>> _shopCouponsCache = {};
  Map<int, List<Coupon>> _platformCouponsCache = {};
  Map<int, List<Coupon>> _freeshipCouponsCache = {};

  // Dynamic shipping fees
  Map<int, double> _shippingFees = {};

  @override
  void initState() {
    super.initState();
    print('[CheckoutScreen] checkoutData: ${widget.checkoutData}');
    print('[CheckoutScreen] items: ${widget.items.length} items');

    _checkoutService = CheckoutService();
    _loadCouponsFromData();
    _restoreSelectedVouchers();
    _initializeDefaultAddress();
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return formatter.format(amount).replaceAll(',', '.');
  }

  /// Khôi phục voucher đã chọn từ checkoutData
  /// Khôi phục voucher đã chọn từ checkoutData
  void _restoreSelectedVouchers() {
    try {
      // Lấy các map voucher đã chọn từ backend
      final selectedShopCoupons =
          widget.checkoutData['selectedShopCoupons']
              as Map<dynamic, dynamic>? ??
          {};
      final selectedPlatformCoupons =
          widget.checkoutData['selectedPlatformCoupons']
              as Map<dynamic, dynamic>? ??
          {};
      final selectedFreeshipCoupons =
          widget.checkoutData['selectedFreeshipCoupons']
              as Map<dynamic, dynamic>? ??
          {};

      print('[CheckoutScreen] Selected shop coupons: $selectedShopCoupons');
      print(
        '[CheckoutScreen] Selected platform coupons: $selectedPlatformCoupons',
      );
      print(
        '[CheckoutScreen] Selected freeship coupons: $selectedFreeshipCoupons',
      );

      // Lấy danh sách tất cả shopId từ cart
      final groupedCart =
          widget.checkoutData['groupedCart'] as Map<String, dynamic>? ?? {};

      for (var shopIdKey in groupedCart.keys) {
        final shopIdInt = int.tryParse(shopIdKey.toString()) ?? 0;
        if (shopIdInt == 0) continue;

        final selectedVoucher = ShopVoucherSelection();
        bool hasSelection = false;

        // Khôi phục shop coupon
        if (selectedShopCoupons.containsKey(shopIdInt) ||
            selectedShopCoupons.containsKey(shopIdInt.toString())) {
          final couponId =
              selectedShopCoupons[shopIdInt] ??
              selectedShopCoupons[shopIdInt.toString()];
          if (couponId != null) {
            selectedVoucher.shopCouponId = int.tryParse(couponId.toString());
            hasSelection = true;
          }
        }

        // Khôi phục platform coupon
        if (selectedPlatformCoupons.containsKey(shopIdInt) ||
            selectedPlatformCoupons.containsKey(shopIdInt.toString())) {
          final couponId =
              selectedPlatformCoupons[shopIdInt] ??
              selectedPlatformCoupons[shopIdInt.toString()];
          if (couponId != null) {
            selectedVoucher.platformCouponId = int.tryParse(
              couponId.toString(),
            );
            hasSelection = true;
          }
        }

        // Khôi phục freeship coupon
        if (selectedFreeshipCoupons.containsKey(shopIdInt) ||
            selectedFreeshipCoupons.containsKey(shopIdInt.toString())) {
          final couponId =
              selectedFreeshipCoupons[shopIdInt] ??
              selectedFreeshipCoupons[shopIdInt.toString()];
          if (couponId != null) {
            selectedVoucher.freeshipCouponId = int.tryParse(
              couponId.toString(),
            );
            hasSelection = true;
          }
        }

        // Chỉ thêm vào map nếu có ít nhất 1 voucher được chọn
        if (hasSelection) {
          _selectedVouchers[shopIdInt] = selectedVoucher;
        }
      }

      if (_selectedVouchers.isNotEmpty) {
        setState(() {});
      }
    } catch (e) {
      print('[CheckoutScreen] Error restoring vouchers: $e');
      print('[CheckoutScreen] Stack trace: ${StackTrace.current}');
    }
  }

  /// Initialize default address and load shipping fees
  void _initializeDefaultAddress() {
    final addresses = widget.checkoutData['addresses'] as List? ?? [];

    if (addresses.isNotEmpty) {
      // Find default address
      Map<String, dynamic>? defaultAddr;
      for (var addr in addresses) {
        if (addr is Map<String, dynamic> &&
            (addr['default'] == true || addr['isDefault'] == true)) {
          defaultAddr = addr;
          break;
        }
      }

      // If no default, use first address
      if (defaultAddr == null && addresses.isNotEmpty) {
        defaultAddr = addresses.first as Map<String, dynamic>;
      }

      if (defaultAddr != null) {
        setState(() {
          _selectedAddress = defaultAddr;
        });

        // Load shipping fees for default address
        _loadAllShippingFees(defaultAddr['id']);
      }
    }
  }

  /// Load shipping fees for all shops when address changes
  Future<void> _loadAllShippingFees(String addressId) async {
    if (addressId.isEmpty) return;

    setState(() => _isLoadingShippingFee = true);

    final groupedByShop = _groupItemsByShop();
    final Map<int, double> newFees = {};

    try {
      // Load fee for each shop
      for (var shopId in groupedByShop.keys) {
        final fee = await _loadShippingFee(addressId, shopId);
        newFees[shopId] = fee;
      }

      setState(() {
        _shippingFees = newFees;
        _isLoadingShippingFee = false;
      });
    } catch (e) {
      print('[Checkout] Error loading shipping fees: $e');
      setState(() => _isLoadingShippingFee = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load shipping fees : $e')),
      );
    }
  }

  /// Load shipping fee for a specific shop and address
  Future<double> _loadShippingFee(String addressId, int shopId) async {
    try {
      // Call your API: POST /shipping-fee
      final result = await _checkoutService.getShippingFee(
        addressId: addressId,
        shopId: shopId,
      );

      if (result['success'] == true) {
        return (result['fee'] as num?)?.toDouble() ?? 30000.0;
      }

      return 30000.0; // Default fallback
    } catch (e) {
      print('[Checkout] Error loading fee for shop $shopId: $e');
      return 30000.0;
    }
  }

  /// Load coupons from checkoutData
  void _loadCouponsFromData() {
    try {
      final groupedCart =
          widget.checkoutData['groupedCart'] as Map<String, dynamic>? ?? {};

      for (var shopId in groupedCart.keys) {
        final shopIdInt = int.tryParse(shopId.toString()) ?? 0;

        // Shop coupons
        if (widget.checkoutData['shopCoupons'] is Map) {
          final shopCouponsMap = widget.checkoutData['shopCoupons'] as Map;
          final couponsData = shopCouponsMap[shopId] ?? [];
          if (couponsData is List) {
            _shopCouponsCache[shopIdInt] = couponsData
                .map(
                  (c) => c is Map
                      ? Coupon.fromJson(c as Map<String, dynamic>)
                      : c as Coupon,
                )
                .toList();
          }
        }

        // Platform coupons
        if (widget.checkoutData['platformCoupons'] is List) {
          final platformCouponsData =
              widget.checkoutData['platformCoupons'] as List;
          _platformCouponsCache[shopIdInt] = platformCouponsData
              .map(
                (c) => c is Map
                    ? Coupon.fromJson(c as Map<String, dynamic>)
                    : c as Coupon,
              )
              .toList();
        }

        // Freeship coupons
        if (widget.checkoutData['freeshipCoupons'] is List) {
          final freeshipCouponsData =
              widget.checkoutData['freeshipCoupons'] as List;
          _freeshipCouponsCache[shopIdInt] = freeshipCouponsData
              .map(
                (c) => c is Map
                    ? Coupon.fromJson(c as Map<String, dynamic>)
                    : c as Coupon,
              )
              .toList();
        }
      }

      setState(() {});
    } catch (e) {
      print('Error loading coupons from data: $e');
    }
  }

  /// Reload addresses from API
  Future<void> _reloadAddresses() async {
    try {
      // TODO: Call API to get fresh address list
      // final result = await _checkoutService.getAddresses(widget.userId);
      // if (result['success'] == true) {
      //   setState(() {
      //     widget.checkoutData['addresses'] = result['addresses'];
      //   });
      // }

      print('[Checkout] Reload addresses - API call needed');
    } catch (e) {
      print('[Checkout] Error reloading addresses: $e');
    }
  }

  /// Group items by shop
  Map<int, List<CartItemView>> _groupItemsByShop() {
    final Map<int, List<CartItemView>> grouped = {};
    for (var item in widget.items) {
      grouped.putIfAbsent(item.shopId, () => []);
      grouped[item.shopId]!.add(item);
    }
    return grouped;
  }

  /// Calculate subtotal for a shop
  double _calculateShopSubtotal(List<CartItemView> items) {
    double total = 0;
    for (var item in items) {
      final price = item.flashSalePrice ?? item.price;
      total += price * item.quantity;
    }
    return total;
  }

  /// Validate xem có thể chọn voucher này không
  Map<String, dynamic> _validateVoucherSelection({
  required int shopId,
  required String type,
  required Coupon coupon,
  required double subtotal,
}) {
  final vouchers = _selectedVouchers[shopId];
  double applicableAmount = subtotal;

  // Case 1: Đang chọn SHOP voucher
  if (type == 'shop') {
    // Nếu đã có platform voucher, cần kiểm tra ngược lại
    if (vouchers?.platformCouponId != null) {
      final platformCoupon = _platformCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.platformCouponId,
        orElse: () => Coupon(),
      );

      if (platformCoupon != null && platformCoupon.couponId != null) {
        // Tính số tiền sau khi trừ shop voucher mới
        final shopDiscount = _calculateCouponDiscount(coupon, subtotal);
        final amountAfterShop = subtotal - shopDiscount;

        // Kiểm tra platform voucher còn hợp lệ không
        final minPlatform = platformCoupon.minOrderAmount ?? 0;
        if (amountAfterShop < minPlatform) {
          return {
            'isValid': false,
            'message':
                'Using this shop voucher will make your Platform voucher invalid (requires min ₫${_formatCurrency(minPlatform)}). Please remove Platform voucher first.',
          };
        }
      }
    }

    // Kiểm tra điều kiện tối thiểu của shop voucher
    final minAmount = coupon.minOrderAmount ?? 0;
    if (subtotal < minAmount) {
      final needed = minAmount - subtotal;
      return {
        'isValid': false,
        'message':
            'You need to add ₫${_formatCurrency(needed)} more to use this voucher (min order: ₫${_formatCurrency(minAmount)})',
      };
    }
  }
  
  // Case 2: Đang chọn PLATFORM voucher
  else if (type == 'platform') {
    // ✅ KIỂM TRA XEM COUPON ID NÀY ĐÃ ĐƯỢC SHOP KHÁC SỬ DỤNG CHƯA
    final usage = _checkPlatformCouponUsage(shopId, coupon.couponId!);
    if (usage['isUsed'] == true) {
      return {
        'isValid': false,
        'message':
            'This Platform voucher (${coupon.code}) is already being used by "${usage['shopName']}". Each voucher can only be used once per order.',
      };
    }

    // Trừ đi shop discount nếu đã chọn
    if (vouchers?.shopCouponId != null) {
      final shopCoupon = _shopCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.shopCouponId,
        orElse: () => Coupon(),
      );

      if (shopCoupon != null && shopCoupon.couponId != null) {
        final shopDiscount = _calculateCouponDiscount(shopCoupon, subtotal);
        applicableAmount = subtotal - shopDiscount;
      }
    }

    // Kiểm tra điều kiện tối thiểu
    final minAmount = coupon.minOrderAmount ?? 0;
    if (applicableAmount < minAmount) {
      final needed = minAmount - applicableAmount;
      return {
        'isValid': false,
        'message': vouchers?.shopCouponId != null
            ? 'After Shop voucher discount, order is ₫${_formatCurrency(applicableAmount)}. You need ₫${_formatCurrency(needed)} more to use this voucher (min: ₫${_formatCurrency(minAmount)})'
            : 'You need to add ₫${_formatCurrency(needed)} more to use this voucher (min order: ₫${_formatCurrency(minAmount)})',
      };
    }
  }
  
  // Case 3: Đang chọn FREESHIP voucher
  else if (type == 'freeship') {
    // ✅ KIỂM TRA XEM COUPON ID NÀY ĐÃ ĐƯỢC SHOP KHÁC SỬ DỤNG CHƯA
    final usage = _checkFreeshipCouponUsage(shopId, coupon.couponId!);
    if (usage['isUsed'] == true) {
      return {
        'isValid': false,
        'message':
            'This Freeship voucher (${coupon.code}) is already being used by "${usage['shopName']}". Each voucher can only be used once per order.',
      };
    }

    final minAmount = coupon.minOrderAmount ?? 0;
    if (subtotal < minAmount) {
      final needed = minAmount - subtotal;
      return {
        'isValid': false,
        'message':
            'You need to add ₫${_formatCurrency(needed)} more to use this voucher (min order: ₫${_formatCurrency(minAmount)})',
      };
    }
  }

  return {'isValid': true, 'message': null};
}

  /// Calculate total price
  double _calculateTotal() {
    double total = 0;
    for (var item in widget.items) {
      final price = item.flashSalePrice ?? item.price;
      total += price * item.quantity;
    }
    return total;
  }

  /// Get shipping fee for a shop (from dynamic fees or fallback)
  double _getShippingFee(int shopId) {
    return _shippingFees[shopId] ?? 30000.0;
  }

  /// Get selected address
  Map<String, dynamic> _getSelectedAddress() {
    if (_selectedAddress != null) {
      return _selectedAddress!;
    }

    final addresses = widget.checkoutData['addresses'] as List? ?? [];
    if (addresses.isNotEmpty) {
      for (var addr in addresses) {
        if (addr is Map &&
            (addr['default'] == true || addr['isDefault'] == true)) {
          return addr as Map<String, dynamic>;
        }
      }
      return addresses.first as Map<String, dynamic>;
    }
    return {};
  }

  /// Calculate total shipping fees
  double _calculateTotalShippingFee() {
    double total = 0;
    final groupedByShop = _groupItemsByShop();
    for (var shopId in groupedByShop.keys) {
      total += _getShippingFee(shopId);
    }
    return total;
  }

  /// Calculate discount for a coupon
  double _calculateCouponDiscount(Coupon coupon, double subtotal) {
    if (subtotal < (coupon.minOrderAmount ?? 0)) {
      return 0;
    }

    double discount = 0;
    if (coupon.discountType == 'PERCENT') {
      discount = subtotal * (coupon.discountValue ?? 0) / 100;
      if (coupon.maxDiscount != null && discount > coupon.maxDiscount!) {
        discount = coupon.maxDiscount!;
      }
    } else {
      discount = coupon.discountValue ?? 0;
    }

    return discount;
  }

  /// Calculate all discounts for a shop
  Map<String, double> _calculateShopDiscounts(
    int shopId,
    List<CartItemView> items,
  ) {
    final subtotal = _calculateShopSubtotal(items);
    final vouchers = _selectedVouchers[shopId];

    double shopDiscount = 0;
    double platformDiscount = 0;
    double freeshipDiscount = 0;

    // Shop coupon discount
    if (vouchers?.shopCouponId != null) {
      final coupon = _shopCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.shopCouponId,
        orElse: () => Coupon(),
      );
      if (coupon != null && coupon.couponId != null) {
        shopDiscount = _calculateCouponDiscount(coupon, subtotal);
      }
    }

    // Platform coupon discount
    if (vouchers?.platformCouponId != null) {
      final coupon = _platformCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.platformCouponId,
        orElse: () => Coupon(),
      );
      if (coupon != null && coupon.couponId != null) {
        final afterShopDiscount = subtotal - shopDiscount;
        platformDiscount = _calculateCouponDiscount(coupon, afterShopDiscount);
      }
    }

    // // Freeship coupon discount
    // if (vouchers?.freeshipCouponId != null) {
    //   final coupon = _freeshipCouponsCache[shopId]?.firstWhere(
    //     (c) => c.couponId == vouchers!.freeshipCouponId,
    //     orElse: () => Coupon(),
    //   );
    //   if (coupon != null && coupon.couponId != null) {
    //     final shippingFee = _getShippingFee(shopId);
    //     freeshipDiscount = _calculateCouponDiscount(coupon, shippingFee);
    //   }
    // }
    // Freeship coupon discount
    if (vouchers?.freeshipCouponId != null) {
      final coupon = _freeshipCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.freeshipCouponId,
        orElse: () => Coupon(),
      );

      if (coupon != null && coupon.couponId != null) {
        final shippingFee = _getShippingFee(shopId);

        // ← SỬA LẠI ĐOẠN NÀY
        // Kiểm tra điều kiện minOrderAmount với SUBTOTAL, không phải shipping fee
        final minAmount = coupon.minOrderAmount ?? 0;
        if (subtotal < minAmount) {
          freeshipDiscount = 0;
        } else {
          // Tính discount dựa trên shipping fee
          if (coupon.discountType == 'PERCENT') {
            freeshipDiscount = shippingFee * (coupon.discountValue ?? 0) / 100;
            if (coupon.maxDiscount != null &&
                freeshipDiscount > coupon.maxDiscount!) {
              freeshipDiscount = coupon.maxDiscount!;
            }
          } else {
            // AMOUNT: Lấy min giữa discount value và shipping fee
            freeshipDiscount = (coupon.discountValue ?? 0) < shippingFee
                ? (coupon.discountValue ?? 0)
                : shippingFee;
          }
        }
      } else {
        print('❌ [Discount] Coupon not found in cache!');
      }
    }

    return {
      'subtotal': subtotal,
      'shopDiscount': shopDiscount,
      'platformDiscount': platformDiscount,
      'freeshipDiscount': freeshipDiscount,
      'total': subtotal - shopDiscount - platformDiscount - freeshipDiscount,
    };
  }

  /// Calculate total discounts
  Map<String, double> _calculateTotalDiscounts() {
    final groupedByShop = _groupItemsByShop();
    double totalShopDiscount = 0;
    double totalPlatformDiscount = 0;
    double totalFreeshipDiscount = 0;

    for (var shopId in groupedByShop.keys) {
      final discounts = _calculateShopDiscounts(shopId, groupedByShop[shopId]!);
      totalShopDiscount += discounts['shopDiscount'] ?? 0;
      totalPlatformDiscount += discounts['platformDiscount'] ?? 0;
      totalFreeshipDiscount += discounts['freeshipDiscount'] ?? 0;
    }

    return {
      'shopDiscount': totalShopDiscount,
      'platformDiscount': totalPlatformDiscount,
      'freeshipDiscount': totalFreeshipDiscount,
      'total':
          totalShopDiscount + totalPlatformDiscount + totalFreeshipDiscount,
    };
  }

  /// Build address display text
  String _buildAddressText(Map<String, dynamic> address) {
    if (address.isEmpty) return 'Choose address';
    final street = address['street'] ?? '';
    final wardName = address['wardName'] ?? '';
    final districtName = address['districtName'] ?? '';
    final provinceName = address['provinceName'] ?? '';
    final phone = address['phone'] ?? '';
    return '$street, $wardName, $districtName, $provinceName\n$phone';
  }

  /// Show address selection with AddressManagementWidget
  void _showAddressSelection() {
    final addresses = widget.checkoutData['addresses'] as List? ?? [];

    final addressList = addresses.map((addr) {
      if (addr is Map<String, dynamic>) {
        return addr;
      }
      return <String, dynamic>{};
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: AddressManagementWidget(
          addresses: addressList,
          onAddressSelected: (address) async {
            Navigator.pop(ctx);

            // Update selected address
            setState(() {
              _selectedAddress = address;
            });

            // Reload shipping fees for new address
            await _loadAllShippingFees(address['id']);
          },
          onAddressAdded: (address) async {
            // TODO: Call API to add address
            final result = await AddressService().addAddress(
              address
            );

            setState(() {
              final updatedAddresses = List<Map<String, dynamic>>.from(
                widget.checkoutData['addresses'] as List? ?? [],
              );

              final newAddress = {
                ...address,
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
              };

              updatedAddresses.add(newAddress);
              widget.checkoutData['addresses'] = updatedAddresses;
            });

            // Reload addresses from server
            await _reloadAddresses();

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('New address added')));
          },
          onAddressUpdated: (address) async {
            // TODO: Call API to update address
            // final result = await AddressService().updateAddress(widget.userId, address);

            setState(() {
              final updatedAddresses = List<Map<String, dynamic>>.from(
                widget.checkoutData['addresses'] as List? ?? [],
              );
              final index = updatedAddresses.indexWhere(
                (a) => a['id'] == address['id'],
              );
              if (index != -1) {
                updatedAddresses[index] = address;
                widget.checkoutData['addresses'] = updatedAddresses;

                if (_selectedAddress?['id'] == address['id']) {
                  _selectedAddress = address;
                  // Reload shipping fees if current address is updated
                  _loadAllShippingFees(address['id']);
                }
              }
            });

            // Reload addresses from server
            await _reloadAddresses();

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Address updated')));
          },
        ),
      ),
    );
  }

  /// Place order
  Future<void> _placeOrder() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final cartItemIds = widget.items.map((item) => item.cartItemId).toList();
      final groupedByShop = _groupItemsByShop();
      final shopCouponsList = <ShopCouponDto>[];

      for (var shopId in groupedByShop.keys) {
        final vouchers = _selectedVouchers[shopId];
        shopCouponsList.add(
          ShopCouponDto(
            shopId: shopId,
            shopCouponId: vouchers?.shopCouponId,
            platformCouponId: vouchers?.platformCouponId,
            freeshipCouponId: vouchers?.freeshipCouponId,
          ),
        );
      }

      final checkoutToken =
          widget.checkoutData['token'] ??
          widget.checkoutData['checkoutToken'] ??
          '';
      final selectedAddr = _getSelectedAddress();
      final addressId = selectedAddr['id'] ?? '';

      final orderData = CheckCartItem(
        cartItemIds: cartItemIds,
        shopCoupons: shopCouponsList,
        methodPayment: _selectedPaymentMethod,
        idAddress: addressId,
        token: checkoutToken,
      );
      try {
  final result = await _checkoutService.placeOrder(orderData);

  final orderId = result['orderId'];

  if (_selectedPaymentMethod == 'COD') {
    _showSuccessDialog(orderId);
  } else {
    if (result['payment'] == true && result['url'] != null) {
            final paymentUrl = result['url'] as String;
            final returnUrl = 'vnpay-return';

            final paymentResult = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    PaymentWebView(url: paymentUrl, returnUrl: returnUrl),
              ),
            );

            if (paymentResult != null && paymentResult['success'] == true) {
              _showSuccessDialog('Payment successful');
            } else if (paymentResult?['cancelled'] == true) {
              _showErrorDialog('Payment cancelled');
            }
          }
  }

} on ApiException catch (e) {
  if (e.statusCode == 410) {
    _showErrorDialog('Checkout đã hết hạn');
  } else {
    _showErrorDialog(e.message);
  }
} catch (e) {
  _showErrorDialog('Unexpected error occurred');
}

      // final result = await _checkoutService.placeOrder(orderData);

      // if (result['statusCode'] != null) {
      //   final statusCode = result['statusCode'] as int;
      //   final errorMsg = result['message'] ?? 'Unknown error';

      //   if (statusCode == 409 || statusCode == 410) {
      //     _showErrorDialogWithAction(
      //       'Invalid checkout session',
      //       errorMsg,
      //       actionText: 'Quay lại',
      //       onAction: () {
      //         Navigator.of(context).pop();
      //         Navigator.of(context).pop();
      //       },
      //     );
      //   } else {
      //     _showErrorDialog(errorMsg);
      //   }
      //   return;
      // }

      // if (result['success'] == true) {
      //   final orderId = result['orderId'] as String?;

      //   if (_selectedPaymentMethod == 'COD') {
      //     _showSuccessDialog(orderId ?? 'N/A');
      //   } else {
      //     if (result['payment'] == true && result['url'] != null) {
      //       final paymentUrl = result['url'] as String;
      //       final returnUrl = 'vnpay-return';

      //       final paymentResult = await Navigator.push(
      //         context,
      //         MaterialPageRoute(
      //           builder: (context) =>
      //               PaymentWebView(url: paymentUrl, returnUrl: returnUrl),
      //         ),
      //       );

      //       if (paymentResult != null && paymentResult['success'] == true) {
      //         _showSuccessDialog('Payment successful');
      //       } else if (paymentResult?['cancelled'] == true) {
      //         _showErrorDialog('Payment cancelled');
      //       }
      //     }
      //   }
      // } else {
      //   _showErrorDialog(result['message'] ?? result['errors'].toString() ?? 'Payment error');
      // }
    } catch (e) {
      _showErrorDialog('$e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showSuccessDialog(String orderId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Order placed successfully'),
        content: Text('Order ID: $orderId'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialogWithAction(
    String title,
    String message, {
    String actionText = 'OK',
    VoidCallback? onAction,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onAction?.call();
            },
            child: Text(actionText),
          ),
        ],
      ),
    );
  }



  /// Kiểm tra xem coupon Platform này đã được shop khác sử dụng chưa
Map<String, dynamic> _checkPlatformCouponUsage(int currentShopId, int couponId) {
  for (var entry in _selectedVouchers.entries) {
    // Bỏ qua shop hiện tại
    if (entry.key == currentShopId) continue;
    
    // Kiểm tra xem shop khác có đang dùng coupon này không
    if (entry.value.platformCouponId == couponId) {
      final shopName = _getShopName(entry.key);
      return {
        'isUsed': true,
        'shopId': entry.key,
        'shopName': shopName,
      };
    }
  }
  return {'isUsed': false};
}

/// Kiểm tra xem coupon Freeship này đã được shop khác sử dụng chưa
Map<String, dynamic> _checkFreeshipCouponUsage(int currentShopId, int couponId) {
  for (var entry in _selectedVouchers.entries) {
    // Bỏ qua shop hiện tại
    if (entry.key == currentShopId) continue;
    
    // Kiểm tra xem shop khác có đang dùng coupon này không
    if (entry.value.freeshipCouponId == couponId) {
      final shopName = _getShopName(entry.key);
      return {
        'isUsed': true,
        'shopId': entry.key,
        'shopName': shopName,
      };
    }
  }
  return {'isUsed': false};
}

/// Lấy tên shop theo shopId
String _getShopName(int shopId) {
  final groupedByShop = _groupItemsByShop();
  final shopItems = groupedByShop[shopId];
  return shopItems?.first.shopName ?? 'Unknown Shop';
}

  @override
  Widget build(BuildContext context) {
    final groupedByShop = _groupItemsByShop();
    final total = _calculateTotal();
    final totalShippingFee = _calculateTotalShippingFee();
    final totalDiscounts = _calculateTotalDiscounts();
    final grandTotal = total + totalShippingFee - totalDiscounts['total']!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your order'),
        elevation: 0,
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Address Section
                Container(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: _showAddressSelection,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: Color(0xFFEE4D2D),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Delivery address',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _buildAddressText(_getSelectedAddress()),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Shop Items
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: groupedByShop.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final shopId = groupedByShop.keys.toList()[index];
                    final shopItems = groupedByShop[shopId]!;
                    final shopName = shopItems.first.shopName;
                    final shopSubtotal = _calculateShopSubtotal(shopItems);

                    return _buildShopSection(
                      shopId: shopId,
                      shopName: shopName,
                      items: shopItems,
                      subtotal: shopSubtotal,
                    );
                  },
                ),

                const SizedBox(height: 8),

                // Price Summary
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildPriceSummaryRow('Total', total),
                      const SizedBox(height: 8),
                      _buildPriceSummaryRow(
                        'Shipping fee',
                        totalShippingFee,
                        color: Colors.grey,
                      ),
                      if (totalDiscounts['shopDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Shop Voucher Discount',
                          -(totalDiscounts['shopDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      if (totalDiscounts['platformDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Platform Voucher Discount',
                          -(totalDiscounts['platformDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      if (totalDiscounts['freeshipDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Free Shipping Discount',
                          -(totalDiscounts['freeshipDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      const Divider(height: 24),
                      _buildPriceSummaryRow(
                        'Grand Total',
                        grandTotal,
                        bold: true,
                        fontSize: 18,
                        color: const Color(0xFFEE4D2D),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Payment Method
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment method',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentOption('COD', 'Cash on delivery'),
                      _buildPaymentOption('VNPAY', 'Payment via VNPay'),
                    ],
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          // Loading overlay
          if (_isLoadingShippingFee)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFFEE4D2D)),
                        SizedBox(height: 16),
                        Text('Calculating shipping fee...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isProcessing || _isLoadingShippingFee
                ? null
                : _placeOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEE4D2D),
              disabledBackgroundColor: Colors.grey[300],
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),

            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Place order • ₫${_formatCurrency(grandTotal)}', // ← ĐÃ SỬA
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // Build shop section (simplified - keep your existing implementation)
  Widget _buildShopSection({
    required int shopId,
    required String shopName,
    required List<CartItemView> items,
    required double subtotal,
  }) {
    final isExpanded = _expandedShops[shopId] ?? true;
    final shippingFee = _getShippingFee(shopId);
    final discounts = _calculateShopDiscounts(shopId, items); // ← Thêm dòng này

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // ... (Shop Header - giữ nguyên)
          if (isExpanded) ...[
            const Divider(height: 1),

            // Items list
            ...items.map((item) => _buildCartItem(item)),

            const Divider(height: 1),

            // Shipping fee display
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shipping fee:',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  Text(
                    '₫${_formatCurrency(shippingFee)}', // ← ĐÃ SỬA
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // ========== THÊM PHẦN NÀY ==========
            const Divider(height: 1),

            // Shop Voucher
            _buildVoucherRow(
              icon: Icons.local_offer,
              label: 'Shop Voucher',
              discount: discounts['shopDiscount'] ?? 0,
              onTap: () => _showVoucherSelection(shopId, 'shop'),
            ),

            // Platform Voucher
            _buildVoucherRow(
              icon: Icons.card_giftcard,
              label: 'Platform Discount',
              discount: discounts['platformDiscount'] ?? 0,
              onTap: () => _showVoucherSelection(shopId, 'platform'),
            ),

            // Freeship Voucher
            _buildVoucherRow(
              icon: Icons.local_shipping,
              label: 'Free Shipping',
              discount: discounts['freeshipDiscount'] ?? 0,
              onTap: () => _showVoucherSelection(shopId, 'freeship'),
            ),
            // ========== KẾT THÚC PHẦN THÊM ==========
          ],
        ],
      ),
    );
  }

  Widget _buildVoucherRow({
    required IconData icon,
    required String label,
    required double discount,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFFEE4D2D)),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            if (discount > 0) ...[
              Text(
                '-₫${_formatCurrency(discount)}', // ← ĐÃ SỬA
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEE4D2D),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Change',
                style: TextStyle(fontSize: 12, color: Colors.blue),
              ),
            ] else ...[
              const Text(
                'Select',
                style: TextStyle(fontSize: 12, color: Colors.blue),
              ),
            ],
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showVoucherSelection(int shopId, String type) {
    List<Coupon> availableCoupons = [];

    if (type == 'shop') {
      availableCoupons = _shopCouponsCache[shopId] ?? [];
    } else if (type == 'platform') {
      availableCoupons = _platformCouponsCache[shopId] ?? [];
    } else if (type == 'freeship') {
      availableCoupons = _freeshipCouponsCache[shopId] ?? [];
    }

    // Tính subtotal của shop
    final shopItems = _groupItemsByShop()[shopId] ?? [];
    final subtotal = _calculateShopSubtotal(shopItems);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      type == 'shop'
                          ? 'Shop Vouchers'
                          : type == 'platform'
                          ? 'Platform Discounts'
                          : 'Free Shipping',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Voucher List
            Expanded(
              child: availableCoupons.isEmpty
                  ? const Center(
                      child: Text(
                        'No vouchers available',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: availableCoupons.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final coupon = availableCoupons[index];
                        final isSelected = _isVoucherSelected(
                          shopId,
                          type,
                          coupon.couponId,
                        );

                        // Validate điều kiện voucher
                        final validation = _validateVoucherSelection(
                          shopId: shopId,
                          type: type,
                          coupon: coupon,
                          subtotal: subtotal,
                        );

                        return _buildVoucherCard(
                          coupon: coupon,
                          isSelected: isSelected,
                          isDisabled: !validation['isValid'],
                          disabledMessage: validation['message'],
                          onTap: () {
                            if (!validation['isValid']) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    validation['message'] ??
                                        'Cannot use this voucher',
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                              return;
                            }

                            setState(() {
                              _selectedVouchers.putIfAbsent(
                                shopId,
                                () => ShopVoucherSelection(),
                              );

                              if (type == 'shop') {
                                _selectedVouchers[shopId]!.shopCouponId =
                                    coupon.couponId;
                                Navigator.pop(ctx);
                                _validateAndRemovePlatformVoucher(
                                  shopId,
                                  subtotal,
                                );
                              } else if (type == 'platform') {
                                _selectedVouchers[shopId]!.platformCouponId =
                                    coupon.couponId;
                                Navigator.pop(ctx);
                              } else if (type == 'freeship') {
                                _selectedVouchers[shopId]!.freeshipCouponId =
                                    coupon.couponId;
                                Navigator.pop(ctx);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _validateAndRemovePlatformVoucher(int shopId, double subtotal) {
    final vouchers = _selectedVouchers[shopId];
    if (vouchers == null || vouchers.platformCouponId == null) return;

    // Lấy thông tin Shop voucher vừa chọn
    final shopCoupon = _shopCouponsCache[shopId]?.firstWhere(
      (c) => c.couponId == vouchers.shopCouponId,
      orElse: () => Coupon(),
    );

    if (shopCoupon == null || shopCoupon.couponId == null) return;

    // Tính số tiền sau khi trừ Shop voucher
    final shopDiscount = _calculateCouponDiscount(shopCoupon, subtotal);
    final amountAfterShop = subtotal - shopDiscount;

    // Lấy thông tin Platform voucher
    final platformCoupon = _platformCouponsCache[shopId]?.firstWhere(
      (c) => c.couponId == vouchers.platformCouponId,
      orElse: () => Coupon(),
    );

    if (platformCoupon == null || platformCoupon.couponId == null) return;

    // Kiểm tra Platform voucher còn hợp lệ không
    final minPlatform = platformCoupon.minOrderAmount ?? 0;
    if (amountAfterShop < minPlatform) {
      // Xóa Platform voucher
      _selectedVouchers[shopId]!.platformCouponId = null;

      // Hiển thị thông báo
      final needed = minPlatform - amountAfterShop;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Platform voucher removed: After Shop discount, order is ₫${amountAfterShop.toStringAsFixed(0)}. Need ₫${needed.toStringAsFixed(0)} more for Platform voucher (min: ₫${minPlatform.toStringAsFixed(0)})',
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  bool _isVoucherSelected(int shopId, String type, int? couponId) {
    final vouchers = _selectedVouchers[shopId];
    if (vouchers == null || couponId == null) return false;

    if (type == 'shop') return vouchers.shopCouponId == couponId;
    if (type == 'platform') return vouchers.platformCouponId == couponId;
    return vouchers.freeshipCouponId == couponId;
  }

  Widget _buildVoucherCard({
    required Coupon coupon,
    required bool isSelected,
    required VoidCallback onTap,
    bool isDisabled = false,
    String? disabledMessage,
  }) {
    final discount = coupon.discountType == 'PERCENT'
        ? '${coupon.discountValue?.toStringAsFixed(0)}% OFF'
        : '₫${_formatCurrency(coupon.discountValue ?? 0)} OFF'; // ← ĐÃ SỬA

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDisabled
                ? Colors.grey.shade300
                : (isSelected ? const Color(0xFFEE4D2D) : Colors.grey.shade300),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isDisabled
              ? Colors.grey.shade100
              : (isSelected ? Colors.orange.shade50 : Colors.white),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDisabled
                        ? Colors.grey.shade400
                        : const Color(0xFFEE4D2D),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    discount,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.code ?? 'NO CODE',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isDisabled
                              ? Colors.grey.shade600
                              : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (coupon.minOrderAmount != null &&
                          coupon.minOrderAmount! > 0)
                        Text(
                          'Min. order ₫${_formatCurrency(coupon.minOrderAmount!)}', // ← ĐÃ SỬA
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFFEE4D2D),
                    size: 24,
                  )
                else if (isDisabled)
                  Icon(Icons.block, color: Colors.grey.shade400, size: 24)
                else
                  Icon(
                    Icons.circle_outlined,
                    color: Colors.grey.shade400,
                    size: 24,
                  ),
              ],
            ),
            if (isDisabled && disabledMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        disabledMessage,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.orange.shade700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Build cart item (simplified)
  Widget _buildCartItem(CartItemView item) {
    final displayPrice = item.flashSalePrice ?? item.price;
    final itemTotal = displayPrice * item.quantity;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: Colors.grey.shade200,
            ),
            child: Icon(Icons.image, size: 30, color: Colors.grey.shade400),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  item.variantName,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₫${_formatCurrency(displayPrice)}', // ← ĐÃ SỬA
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFFEE4D2D),
                      ),
                    ),
                    Text(
                      'x${item.quantity}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: _selectedPaymentMethod,
            onChanged: (v) {
              setState(() => _selectedPaymentMethod = v ?? 'COD');
            },
            activeColor: const Color(0xFFEE4D2D),
          ),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildPriceSummaryRow(
    String label,
    double value, {
    bool bold = false,
    double fontSize = 14,
    Color color = Colors.black,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize - 1,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            color: color,
          ),
        ),
        Text(
          '₫${_formatCurrency(value)}', // ← ĐÃ SỬA
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }
}
