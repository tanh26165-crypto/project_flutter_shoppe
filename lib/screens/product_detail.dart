// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project4/services/product_service.dart';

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

  late Future<Map<String, dynamic>> _future;
  late PageController _pageController;
  int _selectedImageIndex = 0;
  ProductVariant? _selectedVariant;
  Map<String, String> _selectedAttributes = {};
  
  Timer? _countdownTimer;
  Duration? _remainingTime;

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
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) => updateTimer());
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
      // Ưu tiên salePrice nếu có
      // Nếu không có salePrice, tính từ percent
      if (flashSalePercent != null && flashSalePercent > 0) {
        return originalPrice * (100 - flashSalePercent) / 100;
      }
    }
    return originalPrice;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm'),
        centerTitle: true,
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFEE4D2D),
              ),
            );
          }
          if (snap.hasError) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }
          final data = snap.data ?? {};

          // Parse product
          final rawProduct = data['product'] ?? data;
          late final Product product;
          if (rawProduct is Product) {
            product = rawProduct;
          } else if (rawProduct is Map) {
            product = Product.fromJson(Map<String, dynamic>.from(rawProduct));
          } else {
            return const Center(child: Text('Không thể đọc dữ liệu sản phẩm'));
          }

          // Parse variants
          final variantsRaw = (data['variants'] is Iterable) 
              ? List<dynamic>.from(data['variants'] as Iterable) 
              : <dynamic>[];
          final variants = variantsRaw
              .map((v) => ProductVariant.fromJson(
                  v is Map ? Map<String, dynamic>.from(v) : {}))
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
                // Gọi sau khi build xong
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
          final variantAttrsRaw = data['variantAttributes'] as Map<String, dynamic>? ?? {};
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
              _selectedAttributes = Map.from(variantAttributesMap[firstVariantId]!);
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

          // Calculate display price với Flash Sale
          final originalPrice = _selectedVariant?.price ?? basePrice ?? product.price ?? 0.0;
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
          final isFlashSaleActive = hasFlashSale && 
              _remainingTime != null && 
              _remainingTime!.inSeconds > 0;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image carousel
                if (images.isNotEmpty) ...[
                  SizedBox(
                    height: 400,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          onPageChanged: (i) => setState(() => _selectedImageIndex = i),
                          itemCount: images.length,
                          itemBuilder: (_, idx) => Image.network(
                            images[idx],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: Icon(Icons.broken_image, size: 72, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        
                        // Flash Sale Badge on Image
                        if (isFlashSaleActive)
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.red.shade600, Colors.orange.shade500],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.flash_on, color: Colors.white, size: 16),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'FLASH SALE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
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
                            child: Wrap(
                              spacing: 4,
                              children: List.generate(
                                images.length,
                                (i) => Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selectedImageIndex == i 
                                        ? Colors.white 
                                        : Colors.white.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Flash Sale Timer Banner
                      if (isFlashSaleActive) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.red.shade400, Colors.orange.shade400],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.flash_on, color: Colors.white, size: 24),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'FLASH SALE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '-${flashSalePercent ?? 0}%',
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.access_time, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Kết thúc sau:',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _remainingTime != null
                                          ? _formatDuration(_remainingTime!)
                                          : '00:00:00',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Product name
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Rating & reviews
                      Row(
                        children: [
                          if (avgRating > 0) ...[
                            const Icon(Icons.star, color: Colors.orange, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              avgRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Text(
                            '$reviewCount đánh giá',
                            style: TextStyle(color: Colors.grey[600], fontSize: 14),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 12,
                            width: 1,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '0 đã bán',
                            style: TextStyle(color: Colors.grey[600], fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Price section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '₫${_formatPrice(displayPrice)}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: isFlashSaleActive ? Colors.red.shade700 : const Color(0xFFEE4D2D),
                              ),
                            ),
                            if (hasFlashSale && displayPrice < originalPrice) ...[
                              const SizedBox(width: 12),
                              Text(
                                '₫${_formatPrice(originalPrice)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade500,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Stock information
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: availableStock < 10 && isFlashSaleActive
                              ? Colors.red.shade50
                              : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: availableStock < 10 && isFlashSaleActive
                                ? Colors.red.shade200
                                : Colors.blue.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 18,
                              color: availableStock < 10 && isFlashSaleActive
                                  ? Colors.red.shade700
                                  : Colors.blue.shade700,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isFlashSaleActive 
                                  ? 'Flash Sale còn lại: $availableStock sản phẩm'
                                  : 'Kho: $availableStock sản phẩm',
                              style: TextStyle(
                                fontSize: 14,
                                color: availableStock < 10 && isFlashSaleActive
                                    ? Colors.red.shade700
                                    : Colors.blue.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Attribute selectors
                      if (allAttrNames.isNotEmpty) ...[
                        ...allAttrNames.map((attrName) {
                          final values = attrValues[attrName]?.toList() ?? [];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                attrName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: values.map((value) {
                                  final isSelected = _selectedAttributes[attrName] == value;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedAttributes[attrName] = value;
                                      });

                                      final v = _findVariantByAttributes(
                                        variantAttributesMap,
                                        _selectedAttributes,
                                        variants,
                                      );

                                      if (v != null) {
                                        _selectVariant(v, images);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: isSelected 
                                              ? const Color(0xFFEE4D2D)
                                              : Colors.grey.shade300,
                                          width: isSelected ? 2 : 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        color: isSelected 
                                            ? const Color(0xFFEE4D2D).withOpacity(0.1)
                                            : Colors.white,
                                      ),
                                      child: Text(
                                        value,
                                        style: TextStyle(
                                          fontWeight: isSelected 
                                              ? FontWeight.bold 
                                              : FontWeight.normal,
                                          color: isSelected 
                                              ? const Color(0xFFEE4D2D)
                                              : Colors.black87,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }).toList(),
                      ],

                      const SizedBox(height: 8),

                      // Add to cart button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.add_shopping_cart, size: 22),
                          label: Text(
                            isFlashSaleActive 
                                ? 'MUA NGAY - FLASH SALE' 
                                : 'Thêm vào giỏ hàng',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isFlashSaleActive 
                                ? Colors.red.shade600 
                                : const Color(0xFFEE4D2D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                          ),
                          onPressed: _selectedVariant == null || availableStock == 0
                              ? null
                              : () async {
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
                                                  ? '⚡ Đã thêm sản phẩm Flash Sale vào giỏ hàng!'
                                                  : 'Đã thêm "${product.name}" vào giỏ hàng',
                                            ),
                                            backgroundColor: isFlashSaleActive 
                                                ? Colors.red.shade600 
                                                : const Color(0xFFEE4D2D),
                                          ),
                                        );
                                      }
                                    } else {
                                      final variantProduct = Product(
                                        id: _selectedVariant!.variantId,
                                        name: '${product.name} - ${_selectedVariant!.variantName}',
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
                                          content: Text('Đã lưu vào giỏ hàng cục bộ'),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Lỗi: $e')),
                                    );
                                  }
                                },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Shop info card
                      if (shop != null)
                        Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.store,
                                    color: Color(0xFFEE4D2D),
                                    size: 28,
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
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (shop['rating'] != null && shop['rating'] > 0)
                                        Text(
                                          '⭐ ${shop['rating']} | ${data['shopProductCount'] ?? 0} sản phẩm',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text('Ghé thăm shop'),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEE4D2D),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('Xem Shop'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Description
                      const Text(
                        'Chi tiết sản phẩm',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.description
                            .replaceAll(RegExp(r'<[^>]*>'), '')
                            .trim(),
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Reviews section
                      if (reviews.isNotEmpty) ...[
                        const Text(
                          'Đánh giá khách hàng',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...reviews.take(3).map((r) {
                          final rating = r['rating'] ?? 5;
                          final comment = r['comment'] ?? '';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: List.generate(
                                      5,
                                      (i) => Icon(
                                        Icons.star,
                                        size: 16,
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
                            ),
                          );
                        }).toList(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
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