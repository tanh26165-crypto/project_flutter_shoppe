import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project4/models/dto/check_cart_item.dart';
import 'package:project4/models/cart_item_view.dart';
import 'package:project4/models/coupon.dart';
import 'package:project4/screens/payment/webview_flutter.dart';
import 'package:project4/services/address_service.dart';
import 'package:project4/services/checkout_service.dart';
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
    _initializeDefaultAddress();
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
        SnackBar(content: Text('Không thể tải phí vận chuyển: $e')),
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

    // Freeship coupon discount
    if (vouchers?.freeshipCouponId != null) {
      final coupon = _freeshipCouponsCache[shopId]?.firstWhere(
        (c) => c.couponId == vouchers!.freeshipCouponId,
        orElse: () => Coupon(),
      );
      if (coupon != null && coupon.couponId != null) {
        final shippingFee = _getShippingFee(shopId);
        freeshipDiscount = _calculateCouponDiscount(coupon, shippingFee);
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
    if (address.isEmpty) return 'Chọn địa chỉ';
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
            final result = await AddressService().addAddress({
              'userId': widget.userId,
              'address': address,
            });
            
            setState(() {
              final updatedAddresses = List<Map<String, dynamic>>.from(
                widget.checkoutData['addresses'] as List? ?? []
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
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã thêm địa chỉ mới')),
            );
          },
          onAddressUpdated: (address) async {
            // TODO: Call API to update address
            // final result = await AddressService().updateAddress(widget.userId, address);
            
            setState(() {
              final updatedAddresses = List<Map<String, dynamic>>.from(
                widget.checkoutData['addresses'] as List? ?? []
              );
              final index = updatedAddresses.indexWhere(
                (a) => a['id'] == address['id']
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
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã cập nhật địa chỉ')),
            );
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

      final result = await _checkoutService.placeOrder(orderData);

      if (result['statusCode'] != null) {
        final statusCode = result['statusCode'] as int;
        final errorMsg = result['message'] ?? 'Lỗi không xác định';

        if (statusCode == 409 || statusCode == 410) {
          _showErrorDialogWithAction(
            'Phiên thanh toán không hợp lệ',
            errorMsg,
            actionText: 'Quay lại',
            onAction: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
          );
        } else {
          _showErrorDialog(errorMsg);
        }
        return;
      }

      if (result['success'] == true) {
        final orderId = result['orderId'] as String?;

        if (_selectedPaymentMethod == 'COD') {
          _showSuccessDialog(orderId ?? 'N/A');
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
              _showSuccessDialog('Thanh toán thành công');
            } else if (paymentResult?['cancelled'] == true) {
              _showErrorDialog('Đã hủy thanh toán');
            }
          }
        }
      } else {
        _showErrorDialog(result['message'] ?? 'Lỗi thanh toán');
      }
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
        title: const Text('Đặt hàng thành công'),
        content: Text('Mã đơn hàng: $orderId'),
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
        title: const Text('Lỗi'),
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

  @override
  Widget build(BuildContext context) {
    final groupedByShop = _groupItemsByShop();
    final total = _calculateTotal();
    final totalShippingFee = _calculateTotalShippingFee();
    final totalDiscounts = _calculateTotalDiscounts();
    final grandTotal = total + totalShippingFee - totalDiscounts['total']!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của bạn'),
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
                                  'Địa chỉ nhận hàng',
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
                      _buildPriceSummaryRow('Tổng tiền hàng', total),
                      const SizedBox(height: 8),
                      _buildPriceSummaryRow(
                        'Phí vận chuyển',
                        totalShippingFee,
                        color: Colors.grey,
                      ),
                      if (totalDiscounts['shopDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Giảm Voucher Shop',
                          -(totalDiscounts['shopDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      if (totalDiscounts['platformDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Giảm Voucher Sàn',
                          -(totalDiscounts['platformDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      if (totalDiscounts['freeshipDiscount']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceSummaryRow(
                          'Giảm Vận chuyển',
                          -(totalDiscounts['freeshipDiscount'] ?? 0),
                          color: const Color(0xFFEE4D2D),
                        ),
                      ],
                      const Divider(height: 24),
                      _buildPriceSummaryRow(
                        'Thành tiền',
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
                        'Phương thức thanh toán',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentOption('COD', 'Thanh toán khi nhận hàng'),
                      _buildPaymentOption('VNPAY', 'Thanh toán qua VNPay'),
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
                        Text('Đang tính phí vận chuyển...'),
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
            onPressed: _isProcessing || _isLoadingShippingFee ? null : _placeOrder,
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
                    'Đặt hàng • ₫${grandTotal.toStringAsFixed(0)}',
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

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Shop Header
          InkWell(
            onTap: () {
              setState(() {
                _expandedShops[shopId] = !isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.storefront,
                      size: 18,
                      color: Color(0xFFEE4D2D),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      shopName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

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
                    'Phí vận chuyển:',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  Text(
                    '₫${shippingFee.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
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
                      '₫${displayPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFFEE4D2D),
                      ),
                    ),
                    Text(
                      'x${item.quantity}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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
          '₫${value.toStringAsFixed(0)}',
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
                