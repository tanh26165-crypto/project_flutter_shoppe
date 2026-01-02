import 'package:flutter/material.dart';
import 'package:project4/models/dto/Res/product_view_home.dart';
import 'package:project4/models/product.dart';
import 'package:project4/services/image_helper.dart';

class ProductCard extends StatelessWidget {
  final ProductViewHome product;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hình ảnh sản phẩm với badge Flash Sale
            Stack(
              children: [
                // Ảnh sản phẩm
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: product.image.isNotEmpty
                        ? Image.network(
                            normalizeImageUrl(product.image) ,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 50,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey[200],
                                child: Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    strokeWidth: 2,
                                    color: const Color(0xFFEE4D2D),
                                  ),
                                ),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.shopping_bag,
                              color: Colors.grey,
                              size: 50,
                            ),
                          ),
                  ),
                ),
                
                // Badge Flash Sale
                if (product.isFlashSale)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF6B00), Color(0xFFFF8F00)],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(4),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.flash_on,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'FLASH SALE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Badge giảm giá (nếu có)
                if (product.maxDiscountPercent > 0 && !product.isFlashSale)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEE4D2D),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        '-${product.maxDiscountPercent}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Thông tin sản phẩm
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tên sản phẩm
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),

                    // Giá hiển thị
                    Row(
                      children: [
                        const Text(
                          '₫',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFEE4D2D),
                          ),
                        ),
                        Text(
                          _formatPrice(product.displayPrice),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFEE4D2D),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Hàng cuối: Giá gốc hoặc nút thêm giỏ hàng
                    Row(
                      children: [
                        // Hiển thị giá gốc nếu có giảm giá
                        if (product.originalPrice > product.displayPrice)
                          Expanded(
                            child: Text(
                              '₫${_formatPrice(product.originalPrice)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                                decoration: TextDecoration.lineThrough,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        
                        // Spacer nếu không có giá gốc
                        if (product.originalPrice <= product.displayPrice)
                          const Spacer(),

                        // Nút thêm vào giỏ hàng (ẩn nếu Flash Sale)
                        if (!product.isFlashSale && onAddToCart != null)
                          InkWell(
                            onTap: onAddToCart,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEE4D2D).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),

                        // Nếu là Flash Sale, hiển thị icon flash
                        if (product.isFlashSale)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.flash_on,
                              size: 18,
                              color: Color(0xFFFF6B00),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    // Format số với dấu chấm phân cách hàng nghìn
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