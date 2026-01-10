// ignore_for_file: use_build_context_synchronously
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:project4/screens/auth/login_screen.dart';

import 'package:project4/services/product_service.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:project4/services/wish_list_service.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../services/image_helper.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductService _productService = ProductService();
  bool _isWishlisted = false;
  bool _wishlistInitialized = false;

  late Future<Map<String, dynamic>> _future;
  late PageController _pageController;
  int _selectedImageIndex = 0;
  ProductVariant? _selectedVariant;
  Map<String, String> _selectedAttributes = {};

  Timer? _countdownTimer;
  Duration? _remainingTime;

  bool _isDescriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    _future = _productService.fetchProductDetails(widget.productId);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown(DateTime endDate) {
    _countdownTimer?.cancel();

    void updateTimer() {
      final now = DateTime.now();
      final difference = endDate.difference(now);

      if (difference.isNegative) {
        setState(() {
          _remainingTime = Duration.zero;
        });
        _countdownTimer?.cancel();
      } else {
        setState(() {
          _remainingTime = difference;
        });
      }
    }

    updateTimer();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => updateTimer(),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void _selectVariant(ProductVariant variant, List<String> images) {
    setState(() {
      _selectedVariant = variant;
    });

    final url = normalizeImageUrl(variant.image);
    final index = images.indexOf(url);
    if (index >= 0) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _selectedImageIndex = index);
    }
  }

  ProductVariant? _findVariantByAttributes(
    Map<String, Map<String, String>> variantAttributesMap,
    Map<String, String> selectedAttributes,
    List<ProductVariant> variants,
  ) {
    if (selectedAttributes.isEmpty || variants.isEmpty) {
      return variants.isNotEmpty ? variants.first : null;
    }

    for (final varId in variantAttributesMap.keys) {
      final variantAttrs = variantAttributesMap[varId]!;
      bool matches = true;
      for (final attrName in selectedAttributes.keys) {
        if (variantAttrs[attrName] != selectedAttributes[attrName]) {
          matches = false;
          break;
        }
      }
      if (matches) {
        final variantIdInt = int.tryParse(varId) ?? 0;
        return variants.firstWhere(
          (v) => v.variantId == variantIdInt,
          orElse: () => variants.first,
        );
      }
    }

    return variants.isNotEmpty ? variants.first : null;
  }

  double _calculateDisplayPrice({
    required double originalPrice,
    required bool hasFlashSale,
    int? flashSalePercent,
  }) {
    if (hasFlashSale) {
      if (flashSalePercent != null && flashSalePercent > 0) {
        return originalPrice * (100 - flashSalePercent) / 100;
      }
    }
    return originalPrice;
  }

  void _showVariantBottomSheet({
    required BuildContext context,
    required Product product,
    required List<ProductVariant> variants,
    required List<String> images,
    required Map<String, Map<String, String>> variantAttributesMap,
    required Set<String> allAttrNames,
    required Map<String, Set<String>> attrValues,
    required bool hasFlashSale,
    required bool isFlashSaleActive,
    int? flashSalePercent,
    int? flashSaleQuantity,
    double? basePrice,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final originalPrice =
              _selectedVariant?.price ?? basePrice ?? product.price ?? 0.0;
          final displayPrice = _calculateDisplayPrice(
            originalPrice: originalPrice,
            hasFlashSale: hasFlashSale,
            flashSalePercent: flashSalePercent,
          );
          final availableStock = hasFlashSale && flashSaleQuantity != null
              ? flashSaleQuantity
              : (_selectedVariant?.stockQuantity ?? 0);

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          _selectedVariant?.image ?? product.image,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[200],
                            child: const Icon(Icons.image, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₫${_formatPrice(displayPrice)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFEE4D2D),
                              ),
                            ),
                            if (hasFlashSale &&
                                displayPrice < originalPrice) ...[
                              const SizedBox(height: 4),
                              Text(
                                '₫${_formatPrice(originalPrice)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              'Stock: $availableStock',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

                // Variants selection
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: allAttrNames.map((attrName) {
                        final values = attrValues[attrName]?.toList() ?? [];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              attrName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: values.map((value) {
                                final isSelected =
                                    _selectedAttributes[attrName] == value;
                                return GestureDetector(
                                  onTap: () {
                                    setModalState(() {
                                      _selectedAttributes[attrName] = value;
                                    });
                                    setState(() {
                                      _selectedAttributes[attrName] = value;
                                    });

                                    final v = _findVariantByAttributes(
                                      variantAttributesMap,
                                      _selectedAttributes,
                                      variants,
                                    );

                                    if (v != null) {
                                      setModalState(() => _selectedVariant = v);
                                      setState(() => _selectedVariant = v);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFFEE4D2D)
                                            : Colors.grey.shade300,
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                      color: isSelected
                                          ? Colors.red.shade50
                                          : Colors.white,
                                    ),
                                    child: Text(
                                      value,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isSelected
                                            ? const Color(0xFFEE4D2D)
                                            : Colors.black87,
                                        fontWeight: isSelected
                                            ? FontWeight.w500
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Bottom button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedVariant == null || availableStock == 0
                          ? null
                          : () async {
                              Navigator.pop(context);
                              final auth = AuthService();
                              final cart = CartService();
                              final isLogin = await auth.isLoggedIn;
                              try {
                                if (isLogin && _selectedVariant != null) {
                                  final uid = await auth.userId;
                                  if (uid != null) {
                                    await cart.addToRemoteCart(
                                      userId: uid,
                                      variantId: _selectedVariant!.variantId,
                                      quantity: 1,
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isFlashSaleActive
                                              ? '⚡ Added Flash Sale product to cart!'
                                              : 'Added to cart',
                                        ),
                                        backgroundColor: const Color(
                                          0xFFEE4D2D,
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                } else {
                                  final variantProduct = Product(
                                    id: _selectedVariant!.variantId,
                                    name:
                                        '${product.name} - ${_selectedVariant!.variantName}',
                                    description: product.description,
                                    price: displayPrice,
                                    image: _selectedVariant!.image,
                                  );

                                  await cart.addToLocalCart(
                                    variantId: variantProduct.id,
                                    quantity: 1,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to local cart'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isFlashSaleActive
                            ? Colors.red.shade600
                            : const Color(0xFFEE4D2D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        elevation: 0,
                        disabledBackgroundColor: Colors.grey[300],
                      ),
                      child: const Text(
                        'Confirm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Product Details'),
        centerTitle: true,
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFEE4D2D)),
            );
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final data = snap.data ?? {};

          if (!_wishlistInitialized) {
            _isWishlisted = data['isWishlist'] == true;
            _wishlistInitialized = true;
          }

          // Parse product
          final rawProduct = data['product'] ?? data;
          late final Product product;
          if (rawProduct is Product) {
            product = rawProduct;
          } else if (rawProduct is Map) {
            product = Product.fromJson(Map<String, dynamic>.from(rawProduct));
          } else {
            return const Center(child: Text('Invalid product data'));
          }

          // Parse variants
          final variantsRaw = (data['variants'] is Iterable)
              ? List<dynamic>.from(data['variants'] as Iterable)
              : <dynamic>[];
          final variants = variantsRaw
              .map(
                (v) => ProductVariant.fromJson(
                  v is Map ? Map<String, dynamic>.from(v) : {},
                ),
              )
              .toList();

          // Parse flash sale
          final flashSale = data['flashSale'] as Map<String, dynamic>?;
          final hasFlashSale = flashSale != null;

          DateTime? flashSaleEndDate;
          DateTime? flashSaleStartDate;

          if (hasFlashSale) {
            final endDateStr = flashSale['endDate'] as String?;
            final startDateStr = flashSale['startDate'] as String?;

            if (endDateStr != null) {
              flashSaleEndDate = DateTime.tryParse(endDateStr);
              if (flashSaleEndDate != null && _remainingTime == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _startCountdown(flashSaleEndDate!);
                });
              }
            }

            if (startDateStr != null) {
              flashSaleStartDate = DateTime.tryParse(startDateStr);
            }
          }

          final flashSalePrice = hasFlashSale
              ? (flashSale['salePrice'] as num?)?.toDouble()
              : null;
          final flashSalePercent = hasFlashSale
              ? (flashSale['percern'] as int?)
              : null;
          final flashSaleQuantity = hasFlashSale
              ? (flashSale['quantity'] as int?)
              : null;
          final basePrice = hasFlashSale
              ? (flashSale['basePrice'] as num?)?.toDouble()
              : null;

          // Parse images
          final List<String> images = [];
          for (final v in variants) {
            if (v.image.isNotEmpty) {
              final url = normalizeImageUrl(v.image);
              if (!images.contains(url)) images.add(url);
            }
          }
          if (images.isEmpty && product.image.isNotEmpty) {
            images.add(product.image);
          }

          // Parse variantAttributes
          final variantAttrsRaw =
              data['variantAttributes'] as Map<String, dynamic>? ?? {};
          Map<String, Map<String, String>> variantAttributesMap = {};
          variantAttrsRaw.forEach((varId, attrs) {
            if (attrs is List) {
              final attrMap = <String, String>{};
              for (final attr in attrs) {
                if (attr is Map<String, dynamic>) {
                  attr.forEach((key, value) {
                    attrMap[key] = value.toString();
                  });
                }
              }
              variantAttributesMap[varId] = attrMap;
            }
          });

          // Build attribute names and values
          final Set<String> allAttrNames = {};
          final Map<String, Set<String>> attrValues = {};
          variantAttributesMap.forEach((_, attrs) {
            attrs.forEach((attrName, attrValue) {
              allAttrNames.add(attrName);
              if (!attrValues.containsKey(attrName)) {
                attrValues[attrName] = {};
              }
              attrValues[attrName]!.add(attrValue);
            });
          });

          // Initialize selected attributes and variant
          if (_selectedAttributes.isEmpty &&
              variantAttributesMap.isNotEmpty &&
              variants.isNotEmpty) {
            final firstVariantId = variants.first.variantId.toString();
            if (variantAttributesMap.containsKey(firstVariantId)) {
              _selectedAttributes = Map.from(
                variantAttributesMap[firstVariantId]!,
              );
              _selectedVariant = variants.first;
            }
          } else if (_selectedVariant == null && variants.isNotEmpty) {
            _selectedVariant = variants.first;
          }

          // Parse shop
          final shop = data['shop'] as Map<String, dynamic>?;

          // Parse reviews
          final reviewsData = data['reviews'] as Map<String, dynamic>? ?? {};
          final reviews = (reviewsData['data'] is List)
              ? List<dynamic>.from(reviewsData['data'] as List)
              : <dynamic>[];
          final reviewCount = reviews.length;
          final avgRating = reviewsData['averageRating'] as double? ?? 0.0;

          // Calculate display price
          final originalPrice =
              _selectedVariant?.price ?? basePrice ?? product.price ?? 0.0;
          final displayPrice = _calculateDisplayPrice(
            originalPrice: originalPrice,
            hasFlashSale: hasFlashSale,
            flashSalePercent: flashSalePercent,
          );

          // Calculate available stock
          final availableStock = hasFlashSale && flashSaleQuantity != null
              ? flashSaleQuantity
              : (_selectedVariant?.stockQuantity ?? 0);

          // Check if flash sale is active
          final isFlashSaleActive =
              hasFlashSale &&
              _remainingTime != null &&
              _remainingTime!.inSeconds > 0;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image carousel with Flash Sale badge
                      if (images.isNotEmpty) ...[
                        Container(
                          color: Colors.white,
                          child: Stack(
                            children: [
                              SizedBox(
                                height: 375,
                                child: PageView.builder(
                                  controller: _pageController,
                                  onPageChanged: (i) =>
                                      setState(() => _selectedImageIndex = i),
                                  itemCount: images.length,
                                  itemBuilder: (_, idx) => Image.network(
                                    images[idx],
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 72,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (isFlashSaleActive)
                                Positioned(
                                  top: 12,
                                  left: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.red.shade600,
                                          Colors.orange.shade500,
                                        ],
                                      ),
                                      borderRadius: const BorderRadius.only(
                                        topRight: Radius.circular(4),
                                        bottomRight: Radius.circular(4),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.flash_on,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'FLASH SALE',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              Positioned(
                                bottom: 12,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${_selectedImageIndex + 1}/${images.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Flash Sale Timer
                      if (isFlashSaleActive) ...[
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.red.shade400,
                                Colors.orange.shade400,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.flash_on,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'FLASH SALE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _remainingTime != null
                                      ? _formatDuration(_remainingTime!)
                                      : '00:00:00',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Product Info Card
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Price section
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (hasFlashSale &&
                                    displayPrice < originalPrice) ...[
                                  Text(
                                    '₫${_formatPrice(originalPrice)}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade500,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  '₫${_formatPrice(displayPrice)}',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w500,
                                    color: isFlashSaleActive
                                        ? Colors.red.shade600
                                        : const Color(0xFFEE4D2D),
                                  ),
                                ),
                                if (hasFlashSale &&
                                    flashSalePercent != null &&
                                    flashSalePercent > 0) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(2),
                                      border: Border.all(
                                        color: Colors.red.shade600,
                                      ),
                                    ),
                                    child: Text(
                                      '-$flashSalePercent%',
                                      style: TextStyle(
                                        color: Colors.red.shade600,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Product name
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Rating & Stock info
                            Row(
                              children: [
                                if (avgRating > 0) ...[
                                  Row(
                                    children: [
                                      Text(
                                        avgRating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFFEE4D2D),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.star,
                                        color: Color(0xFFEE4D2D),
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                ],

                                Text(
                                  '$reviewCount Reviews',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Text(
                                  '0 Sold',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),

                                const Spacer(),

                                /// ❤️ Wishlist button
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () async {
                                    final auth = AuthService();
                                    final isLogin = await auth.isLoggedIn;

                                    // ❌ CHƯA ĐĂNG NHẬP
                                    if (!isLogin) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            'Vui lòng đăng nhập để thực hiện',
                                          ),
                                          action: SnackBarAction(
                                            label: 'Đăng nhập',
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                                              );
                                            },
                                          ),
                                        ),
                                      );
                                    } else {
                                      try {
                                      if (_isWishlisted) {
                                        await WishListService()
                                            .removeWishlistByProduct(
                                              widget.productId,
                                            );
                                      } else {
                                        await WishListService().addToWishlist(
                                          widget.productId,
                                        );
                                      }

                                      setState(() {
                                        _isWishlisted = !_isWishlisted;
                                      });
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Có lỗi xảy ra'),
                                        ),
                                      );
                                    }
                                    }

                                    // ✅ ĐÃ ĐĂNG NHẬP
                                    
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Icon(
                                      _isWishlisted
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: _isWishlisted
                                          ? Colors.red
                                          : Colors.grey,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Shop info
                      if (shop != null)
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.store,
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
                                      shop['shopName'] ?? 'Shop',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Online ${shop['rating'] ?? 0} minutes ago',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFEE4D2D),
                                  ),
                                  foregroundColor: const Color(0xFFEE4D2D),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: const Text(
                                  'View Shop',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),

                      // Description with See More
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Product Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            AnimatedCrossFade(
                              firstChild: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxHeight: 120,
                                    ),
                                    child: SingleChildScrollView(
                                      physics:
                                          const NeverScrollableScrollPhysics(),

                                      child: Html(
                                        data: product.description,
                                        extensions: [
                                          ImageExtension(
                                            builder: (context) {
                                              final src =
                                                  context.attributes['src'];
                                              if (src == null || src.isEmpty) {
                                                return const SizedBox();
                                              }

                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 8,
                                                    ),
                                                child: CachedNetworkImage(
                                                  imageUrl: src,
                                                  width: double.infinity,
                                                  fit: BoxFit.contain,
                                                  placeholder: (_, __) =>
                                                      const Center(
                                                        child:
                                                            CircularProgressIndicator(),
                                                      ),
                                                  errorWidget: (_, __, ___) =>
                                                      const Icon(
                                                        Icons.broken_image,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                        style: {
                                          "img": Style(display: Display.block),
                                          "body": Style(
                                            margin: Margins.zero,
                                            padding: HtmlPaddings.zero,
                                            fontSize: FontSize(14),
                                            lineHeight: LineHeight(1.6),
                                          ),
                                        },
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 30,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white.withOpacity(0),
                                          Colors.white,
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              secondChild: Html(
                                data: product.description,
                                extensions: [
                                  ImageExtension(
                                    builder: (context) {
                                      final src = context.attributes['src'];
                                      if (src == null || src.isEmpty) {
                                        return const SizedBox();
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: CachedNetworkImage(
                                          imageUrl: src,
                                          width: double.infinity,
                                          fit: BoxFit.contain,
                                          placeholder: (_, __) => const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                          errorWidget: (_, __, ___) =>
                                              const Icon(Icons.broken_image),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                style: {
                                  "img": Style(display: Display.block),
                                  "body": Style(
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    fontSize: FontSize(14),
                                    lineHeight: LineHeight(1.6),
                                  ),
                                },
                              ),
                              crossFadeState: _isDescriptionExpanded
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 300),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _isDescriptionExpanded =
                                        !_isDescriptionExpanded;
                                  });
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFEE4D2D),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _isDescriptionExpanded
                                          ? 'Show Less'
                                          : 'See More',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    Icon(
                                      _isDescriptionExpanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Reviews
                      if (reviews.isNotEmpty)
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Product Ratings',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ...reviews.take(3).map((r) {
                                final rating = r['rating'] ?? 5;
                                final comment = r['comment'] ?? '';
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: List.generate(
                                          5,
                                          (i) => Icon(
                                            Icons.star,
                                            size: 14,
                                            color: i < rating
                                                ? Colors.orange
                                                : Colors.grey[300],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        comment,
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),

                      // You May Also Like Section
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'You May Also Like',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FutureBuilder<Map<String, dynamic>>(
                              future: _productService.fetchProductDetails(
                                widget.productId,
                              ),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const SizedBox(
                                    height: 200,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFFEE4D2D),
                                      ),
                                    ),
                                  );
                                }
                                // Placeholder - you should fetch related products from API
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 0.75,
                                        crossAxisSpacing: 8,
                                        mainAxisSpacing: 8,
                                      ),
                                  itemCount: 4,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        // Navigate to product detail
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: Colors.grey.shade200,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                        top: Radius.circular(4),
                                                      ),
                                                ),
                                                child: Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    size: 48,
                                                    color: Colors.grey[400],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Related Product ${index + 1}',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      height: 1.3,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  const Text(
                                                    '₫99.000',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Color(0xFFEE4D2D),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              // Bottom bar with Add to Cart button
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('Chat'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEE4D2D),
                        side: const BorderSide(color: Color(0xFFEE4D2D)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: availableStock == 0
                            ? null
                            : () {
                                _showVariantBottomSheet(
                                  context: context,
                                  product: product,
                                  variants: variants,
                                  images: images,
                                  variantAttributesMap: variantAttributesMap,
                                  allAttrNames: allAttrNames,
                                  attrValues: attrValues,
                                  hasFlashSale: hasFlashSale,
                                  isFlashSaleActive: isFlashSaleActive,
                                  flashSalePercent: flashSalePercent,
                                  flashSaleQuantity: flashSaleQuantity,
                                  basePrice: basePrice,
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFlashSaleActive
                              ? Colors.red.shade600
                              : const Color(0xFFEE4D2D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          elevation: 0,
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: Text(
                          isFlashSaleActive ? 'Buy Now' : 'Add to Cart',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatPrice(double price) {
    String priceStr = price.toStringAsFixed(0);
    String result = '';
    int count = 0;

    for (int i = priceStr.length - 1; i >= 0; i--) {
      if (count == 3) {
        result = '.$result';
        count = 0;
      }
      result = priceStr[i] + result;
      count++;
    }

    return result;
  }
}
