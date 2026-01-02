import 'package:flutter/material.dart';
import 'package:project4/models/coupon.dart';
import 'package:project4/models/dto/check_cart_item.dart';
import '../models/cart_item_view.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/coupon_service.dart';
import '../services/checkout_service.dart';
import './auth/login_screen.dart';
import './checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<String, bool> selectedItems = {};
  Map<int, bool> shopSelected = {};
  bool _didInitState = false;

  final CouponService _couponService = CouponService();
  late Future<List<CartItemView>> _cartFuture = Future.value([]);
  final CartService _cartService = CartService();

  // Coupons - mỗi shop có voucher riêng
  Map<int, int?> selectedShopCoupon = {};
  Map<int, int?> selectedPlatformCoupon = {};
  Map<int, List<Coupon>> shopCouponsCache = {};
  List<Coupon> platformCoupons = [];

  String _getItemKey(CartItemView item) {
    return "${item.shopId}-${item.variantId}";
  }

  @override
  void initState() {
    super.initState();
    _loadCart();
    loadPlatformCoupons();
  }

  void _loadCart() {
    _didInitState = false;
    final auth = AuthService();
    auth.isLoggedIn.then((isLogged) {
      if (isLogged) {
        auth.userId.then((uid) async {
          if (uid != null) {
            final localItems = await _cartService.getLocalRawItems();
            if (localItems.isNotEmpty) {
              setState(() {
                _cartFuture = _cartService.mergeCart(uid, localItems).then((result) {
                  _cartService.clearLocalCart();
                  return result;
                });
              });
            } else {
              setState(() {
                _cartFuture = _cartService.getCartService();
              });
            }
          }
        });
      } else {
        setState(() {
          _cartFuture = _cartService.getCartService();
        });
      }
    });
  }

  Future<void> loadPlatformCoupons() async {
    try {
      platformCoupons = await _couponService.getCouponPlatForm();
    } catch (_) {
      platformCoupons = [];
    }
    setState(() {});
  }

  Future<void> loadShopCoupons(int shopId) async {
    if (!shopCouponsCache.containsKey(shopId)) {
      try {
        shopCouponsCache[shopId] = await _couponService.getCouponShop(shopId);
      } catch (_) {
        shopCouponsCache[shopId] = [];
      }
    }
    setState(() {});
  }

  Future<void> _updateQuantity(CartItemView item, int newQty) async {
    if (newQty <= 0) {
      await _deleteItem(item);
      return;
    }

    try {
      await _cartService.updateCartItem(
        variantId: item.variantId ?? 0,
        quantity: newQty,
      );

      setState(() {
        item.quantity = newQty;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi cập nhật: $e')));
    }
  }

  double _calculateShopTotal(List<CartItemView> items) {
    double total = 0;
    for (var item in items) {
      final selected = selectedItems[_getItemKey(item)] == true;
      if (!selected) continue;
      final price = item.flashSalePrice ?? item.price;
      total += price * item.quantity;
    }
    return total;
  }

  double calculateDiscount(double subtotal, Coupon coupon) {
    final minOrder = coupon.minOrderAmount ?? 0;
    if (subtotal < minOrder) return 0;

    if (coupon.discountType == "AMOUNT") {
      return (coupon.discountValue ?? 0).toDouble();
    }

    if (coupon.discountType == "PERCENT") {
      final dv = (coupon.discountValue ?? 0).toDouble();
      double discount = subtotal * dv / 100.0;
      if (coupon.maxDiscount != null && discount > coupon.maxDiscount!) {
        discount = coupon.maxDiscount!;
      }
      return discount;
    }
    return 0;
  }

  // Tính tổng tiền cho từng shop
  Map<String, double> _calculateShopBreakdown(int shopId, List<CartItemView> shopItems) {
    double subtotal = _calculateShopTotal(shopItems);
    double shopDiscount = 0;
    double platformDiscount = 0;

    // Giảm giá shop trước
    final shopCouponId = selectedShopCoupon[shopId];
    if (shopCouponId != null && (shopCouponsCache[shopId] ?? []).isNotEmpty) {
      final coupon = shopCouponsCache[shopId]!.firstWhere(
        (c) => c.couponId == shopCouponId,
        orElse: () => Coupon.empty(),
      );
      shopDiscount = calculateDiscount(subtotal, coupon);
    }

    // Sau đó giảm giá platform
    double afterShop = subtotal - shopDiscount;
    if (afterShop < 0) afterShop = 0;

    final platformCouponId = selectedPlatformCoupon[shopId];
    if (platformCouponId != null && platformCoupons.isNotEmpty) {
      final coupon = platformCoupons.firstWhere(
        (c) => c.couponId == platformCouponId,
        orElse: () => Coupon.empty(),
      );
      platformDiscount = calculateDiscount(afterShop, coupon);
    }

    double finalTotal = afterShop - platformDiscount;
    if (finalTotal < 0) finalTotal = 0;

    return {
      'subtotal': subtotal,
      'shopDiscount': shopDiscount,
      'platformDiscount': platformDiscount,
      'total': finalTotal,
    };
  }

  double _calculateGrandTotal(Map<int, List<CartItemView>> byShop) {
    double grandTotal = 0;
    for (var shop in byShop.entries) {
      final breakdown = _calculateShopBreakdown(shop.key, shop.value);
      grandTotal += breakdown['total']!;
    }
    return grandTotal;
  }

  void _setShopSelection(int shopId, bool value, List<CartItemView> shopItems) {
    setState(() {
      shopSelected[shopId] = value;
      for (var it in shopItems) {
        selectedItems[_getItemKey(it)] = value;
      }
    });
  }

  void _checkout(Map<int, List<CartItemView>> byShop) async {
    final auth = AuthService();
    final isLoggedIn = await auth.isLoggedIn;
    
    if (!isLoggedIn) {
      final logged = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (logged == true) {
        _loadCart();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Đăng nhập thành công. Vui lòng nhấn Thanh toán lại."))
        );
      }
      return;
    }

    final uid = await auth.userId;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi: Không tìm thấy userId"))
      );
      return;
    }

    final selectedCartItems = <CartItemView>[];
    selectedItems.forEach((key, selected) {
      if (selected) {
        for (var shop in byShop.values) {
          try {
            final item = shop.firstWhere((item) => _getItemKey(item) == key);
            selectedCartItems.add(item);
            break;
          } catch (_) {}
        }
      }
    });

    if (selectedCartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn sản phẩm để thanh toán"))
      );
      return;
    }

    try {
      final cartItemIds = selectedCartItems.map((item) => item.cartItemId).toList();

      final shopCouponsList = <ShopCouponDto>[];
      byShop.forEach((shopId, items) {
        final hasSelectedItem = items.any((item) => selectedItems[_getItemKey(item)] == true);
        
        if (hasSelectedItem) {
          shopCouponsList.add(ShopCouponDto(
            shopId: shopId,
            shopCouponId: selectedShopCoupon[shopId],
            platformCouponId: selectedPlatformCoupon[shopId],
            freeshipCouponId: null,
          ));
        }
      });

      final checkoutValidationData = CheckCartItem(
        cartItemIds: cartItemIds,
        shopCoupons: shopCouponsList,
        methodPayment: 'COD',
        idAddress: '0',
        token: '',
      );

      final checkoutService = CheckoutService();
      final validateResult = await checkoutService.checkoutCart(uid, checkoutValidationData);

      if (validateResult['success'] == true) {
        final checkoutDataResult = await checkoutService.getCheckoutData(validateResult);
        
        final mergedCheckoutData = {
          ...checkoutDataResult,
          'checkoutToken': checkoutDataResult['checkoutToken'] ?? checkoutDataResult['token'] ?? '',
        };

        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                items: selectedCartItems,
                checkoutData: mergedCheckoutData,
                userId: uid,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Lỗi: ${validateResult['message'] ?? 'Không thể xác thực giỏ hàng'}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    }
  }

  Future<void> _deleteItem(CartItemView item) async {
    final auth = AuthService();
    final isLogin = await auth.isLoggedIn;
    if (isLogin) {
      final uid = await auth.userId;
      if (uid != null) {
        try {
          await _cartService.deleteItem(uid, item.variantId ?? 0);
          _didInitState = false;
          selectedItems.clear();
          shopSelected.clear();
          _loadCart();
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi xóa: $e')));
        }
      }
    } else {
      await _cartService.deleteLocalItem(variantId: item.variantId ?? 0);
      _didInitState = false;
      selectedItems.clear();
      shopSelected.clear();
      _loadCart();
    }
  }

  Widget _buildShopPriceBreakdown(int shopId, List<CartItemView> shopItems) {
    final breakdown = _calculateShopBreakdown(shopId, shopItems);
    final subtotal = breakdown['subtotal']!;
    final shopDiscount = breakdown['shopDiscount']!;
    final platformDiscount = breakdown['platformDiscount']!;
    final total = breakdown['total']!;

    if (subtotal == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border(top: BorderSide(color: Colors.orange.shade100)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng tiền hàng:', style: TextStyle(fontSize: 13)),
              Text('₫${subtotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13)),
            ],
          ),
          if (shopDiscount > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Voucher Shop:', style: TextStyle(fontSize: 13)),
                Text(
                  '-₫${shopDiscount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFFEE4D2D)),
                ),
              ],
            ),
          ],
          if (platformDiscount > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Voucher Platform:', style: TextStyle(fontSize: 13)),
                Text(
                  '-₫${platformDiscount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFFEE4D2D)),
                ),
              ],
            ),
          ],
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng thanh toán:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                '₫${total.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEE4D2D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection(int shopId, List<CartItemView> shopItems) {
    final shopTotal = _calculateShopTotal(shopItems);
    final shopCoupons = shopCouponsCache[shopId] ?? [];
    
    return InkWell(
      onTap: () => _showVoucherDialog(shopId, shopTotal),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200),
            bottom: BorderSide(color: Colors.grey.shade200),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.discount, color: Color(0xFFEE4D2D), size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedShopCoupon[shopId] != null || selectedPlatformCoupon[shopId] != null) ...[
                    if (selectedShopCoupon[shopId] != null)
                      Text(
                        'Shop: ${shopCoupons.firstWhere((c) => c.couponId == selectedShopCoupon[shopId], orElse: () => Coupon.empty()).code ?? ''}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    if (selectedPlatformCoupon[shopId] != null)
                      Text(
                        'Platform: ${platformCoupons.firstWhere((c) => c.couponId == selectedPlatformCoupon[shopId], orElse: () => Coupon.empty()).code ?? ''}',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                  ] else
                    const Text(
                      'Chọn hoặc nhập mã khuyến mãi',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  void _showVoucherDialog(int shopId, double shopTotal) async {
    await loadShopCoupons(shopId);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final shopCoupons = shopCouponsCache[shopId] ?? [];
            
            // Lọc platform coupons đã được chọn bởi shop khác
            final usedPlatformCoupons = selectedPlatformCoupon.entries
                .where((e) => e.key != shopId && e.value != null)
                .map((e) => e.value)
                .toSet();
            
            final availablePlatformCoupons = platformCoupons.where((c) {
              return !usedPlatformCoupons.contains(c.couponId);
            }).toList();
            
            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.75,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Chọn Voucher',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView(
                      children: [
                        // Shop Vouchers
                        if (shopCoupons.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'VOUCHER SHOP',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFEE4D2D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...shopCoupons.map((c) {
                            final isEligible = c.minOrderAmount == null || shopTotal >= c.minOrderAmount!;
                            final isSelected = selectedShopCoupon[shopId] == c.couponId;
                            
                            return Opacity(
                              opacity: isEligible ? 1.0 : 0.5,
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                color: isSelected ? Colors.orange.shade50 : Colors.white,
                                elevation: isSelected ? 2 : 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isSelected ? const Color(0xFFEE4D2D) : Colors.grey.shade300,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: isEligible
                                      ? () {
                                          setState(() {
                                            selectedShopCoupon[shopId] = isSelected ? null : c.couponId;
                                          });
                                          setModalState(() {});
                                        }
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade100,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.local_offer,
                                            color: Color(0xFFEE4D2D),
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                c.code ?? '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Giảm ${c.discountType == "PERCENT" ? "${c.discountValue}%" : "₫${c.discountValue}"}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              Text(
                                                'Đơn tối thiểu: ₫${c.minOrderAmount ?? 0}',
                                                style: TextStyle(
                                                  fontSize: 11,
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
                                        else if (!isEligible)
                                          Text(
                                            'Không đủ điều kiện',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                        
                        const SizedBox(height: 16),
                        
                        // Platform Vouchers
                        if (availablePlatformCoupons.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'VOUCHER PLATFORM',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...availablePlatformCoupons.map((c) {
                            // Tính subtotal sau khi đã giảm shop voucher
                            final breakdown = _calculateShopBreakdown(shopId, shopCouponsCache[shopId] != null ? [] : []);
                            final subtotalAfterShop = shopTotal - (breakdown['shopDiscount'] ?? 0);
                            
                            final isEligible = c.minOrderAmount == null || subtotalAfterShop >= c.minOrderAmount!;
                            final isSelected = selectedPlatformCoupon[shopId] == c.couponId;
                            
                            return Opacity(
                              opacity: isEligible ? 1.0 : 0.5,
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                color: isSelected ? Colors.red.shade50 : Colors.white,
                                elevation: isSelected ? 2 : 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isSelected ? Colors.red : Colors.grey.shade300,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: isEligible
                                      ? () {
                                          setState(() {
                                            selectedPlatformCoupon[shopId] = isSelected ? null : c.couponId;
                                          });
                                          setModalState(() {});
                                        }
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade100,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.card_giftcard,
                                            color: Colors.red,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                c.code ?? '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Giảm ${c.discountType == "PERCENT" ? "${c.discountValue}%" : "₫${c.discountValue}"}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              Text(
                                                'Đơn tối thiểu: ₫${c.minOrderAmount ?? 0}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check_circle,
                                            color: Colors.red,
                                            size: 24,
                                          )
                                        else if (!isEligible)
                                          Text(
                                            'Không đủ điều kiện',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ],
                    ),
                  ),
                  SafeArea(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEE4D2D),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Xác nhận',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
        title: const Text("Giỏ hàng", style: TextStyle(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: FutureBuilder<List<CartItemView>>(
        future: _cartFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFEE4D2D)),
            );
          }
          if (snap.hasError) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }
          
          final items = snap.data ?? [];

          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'Giỏ hàng trống',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hãy thêm sản phẩm vào giỏ hàng nhé!',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEE4D2D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: const Text(
                      'Mua sắm ngay',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }

          if (!_didInitState) {
            selectedItems.clear();
            shopSelected.clear();

            for (var it in items) {
              selectedItems[_getItemKey(it)] = true;
            }

            final Map<int, List<CartItemView>> byShopTmp = {};
            for (var it in items) {
              byShopTmp.putIfAbsent(it.shopId, () => []);
              byShopTmp[it.shopId]!.add(it);
            }
            byShopTmp.forEach((shopId, shopItems) {
              shopSelected[shopId] = shopItems.every((x) => selectedItems[_getItemKey(x)] == true);
            });

            _didInitState = true;
          }

          final Map<int, List<CartItemView>> byShop = {};
          for (var it in items) {
            byShop.putIfAbsent(it.shopId, () => []);
            byShop[it.shopId]!.add(it);
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: byShop.entries.map((entry) {
                    final shopId = entry.key;
                    final shopItems = entry.value;
                    final shopName = shopItems.first.shopName;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Shop header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Checkbox(
                                    value: shopSelected[shopId] ?? false,
                                    activeColor: const Color(0xFFEE4D2D),
                                    onChanged: (v) => _setShopSelection(shopId, v ?? false, shopItems),
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(Icons.store, size: 16, color: Color(0xFFEE4D2D)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    shopName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                              ],
                            ),
                          ),

                          // Products
                          ...shopItems.map((item) {
                            final price = item.flashSalePrice ?? item.price;
                            final itemKey = _getItemKey(item);
                            
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: selectedItems[itemKey] == true,
                                      activeColor: const Color(0xFFEE4D2D),
                                      onChanged: (v) {
                                        setState(() {
                                          selectedItems[itemKey] = v ?? false;
                                          final allSelected = shopItems.every((it) => 
                                            selectedItems[_getItemKey(it)] == true
                                          );
                                          shopSelected[shopId] = allSelected;
                                        });
                                      },
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: Icon(Icons.image, size: 36, color: Colors.grey.shade400),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.productName,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13, height: 1.3),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                          child: Text(
                                            item.variantName,
                                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              "₫${price.toStringAsFixed(0)}",
                                              style: const TextStyle(
                                                color: Color(0xFFEE4D2D),
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Container(
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    border: Border.all(color: Colors.grey.shade300),
                                                    borderRadius: BorderRadius.circular(2),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      InkWell(
                                                        onTap: item.quantity > 1
                                                            ? () => _updateQuantity(item, item.quantity - 1)
                                                            : null,
                                                        child: Container(
                                                          width: 28,
                                                          height: 28,
                                                          alignment: Alignment.center,
                                                          child: Icon(
                                                            Icons.remove,
                                                            size: 14,
                                                            color: item.quantity > 1 ? Colors.black87 : Colors.grey.shade400,
                                                          ),
                                                        ),
                                                      ),
                                                      Container(
                                                        width: 36,
                                                        height: 28,
                                                        alignment: Alignment.center,
                                                        decoration: BoxDecoration(
                                                          border: Border.symmetric(
                                                            vertical: BorderSide(color: Colors.grey.shade300),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          "${item.quantity}",
                                                          style: const TextStyle(fontSize: 13),
                                                        ),
                                                      ),
                                                      InkWell(
                                                        onTap: item.availableQty != null &&
                                                                item.quantity >= item.availableQty!
                                                            ? null
                                                            : () => _updateQuantity(item, item.quantity + 1),
                                                        child: Container(
                                                          width: 28,
                                                          height: 28,
                                                          alignment: Alignment.center,
                                                          child: Icon(
                                                            Icons.add,
                                                            size: 14,
                                                            color: item.availableQty != null &&
                                                                    item.quantity >= item.availableQty!
                                                                ? Colors.grey.shade400
                                                                : Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                InkWell(
                                                  onTap: () => _deleteItem(item),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(4),
                                                    child: Icon(
                                                      Icons.delete_outline,
                                                      size: 20,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),

                          // Voucher section
                          _buildCouponSection(shopId, shopItems),

                          // Price breakdown
                          _buildShopPriceBreakdown(shopId, shopItems),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Bottom bar
              Container(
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Tổng thanh toán:",
                                style: TextStyle(fontSize: 13, color: Colors.black87),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "₫${_calculateGrandTotal(byShop).toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFEE4D2D),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () => _checkout(byShop),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEE4D2D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Mua hàng",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}