import 'package:flutter/material.dart';
import 'package:project4/models/dto/Res/product_view_home.dart';
import 'package:project4/models/product.dart';
import 'package:project4/screens/cart_screen.dart';
import 'package:project4/screens/chat_screen.dart';
import 'package:project4/screens/product_detail.dart';
import 'package:project4/services/product_service.dart';
import 'package:project4/widgets/product_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTab();
}

class _HomeTab extends State<HomeTab> {
  final ProductService _productService = ProductService();
  final ScrollController _scrollController = ScrollController();
  
  String _query = '';
  List<ProductViewHome> _products = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalRows = 0;
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _currentPage < _totalPages) {
        _loadMoreProducts();
      }
    }
  }

  Future<void> _loadProducts({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      if (refresh) {
        _products = [];
        _currentPage = 1;
      }
    });

    try {
      final result = await _productService.fetchProductsWithPagination(
        page: _currentPage,
        // query: _query,
      );

      setState(() {
        _products = result['products'] ?? [];
        _totalPages = result['totalPages'] ?? 1;
        _currentPage = result['page'] ?? 1;
        _totalRows = result['totalRows'] ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreProducts() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _productService.fetchProductsWithPagination(
        page: _currentPage + 1,
        // query: _query,
      );

      setState(() {
        _products.addAll(result['products'] ?? []);
        _totalPages = result['totalPages'] ?? 1;
        _currentPage = result['page'] ?? 1;
        _totalRows = result['totalRows'] ?? 0;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải thêm: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
    });
    // Debounce search
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_query == value && mounted) {
        _loadProducts(refresh: true);
      }
    });
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _openChat() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }

  void _navigateToProductDetail(int productId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: productId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        elevation: 0,
        title: TextField(
          onChanged: _onSearchChanged,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: 'Tìm kiếm sản phẩm...',
            hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Color(0xFFEE4D2D)),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                    onPressed: () {
                      setState(() => _query = '');
                      _loadProducts(refresh: true);
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _openChat,
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            tooltip: 'Chat hỗ trợ',
          ),
          IconButton(
            onPressed: _openCart,
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            tooltip: 'Giỏ hàng',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadProducts(refresh: true),
        color: const Color(0xFFEE4D2D),
        child: _hasError
            ? _buildErrorView()
            : CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Banner quảng cáo
                  SliverToBoxAdapter(
                    child: Container(
                      height: 160,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFFEE4D2D),
                            Colors.orange.shade400,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            top: -20,
                            child: Icon(
                              Icons.local_offer,
                              size: 120,
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.flash_on, color: Colors.white, size: 40),
                                SizedBox(height: 8),
                                Text(
                                  '🎉 FLASH SALE HÔM NAY 🎉',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Giảm giá đến 50%',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Danh mục
                  SliverToBoxAdapter(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildCategory(Icons.local_shipping, 'Miễn Phí\nShip'),
                          _buildCategory(Icons.discount, 'Voucher\nSốc'),
                          _buildCategory(Icons.flash_on, 'Flash\nSale'),
                          _buildCategory(Icons.card_giftcard, 'Quà\nTặng'),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 8)),

                  // Header sản phẩm
                  SliverToBoxAdapter(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.whatshot, color: Color(0xFFEE4D2D), size: 24),
                          const SizedBox(width: 8),
                          const Text(
                            'GỢI Ý HÔM NAY',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const Spacer(),
                          if (_products.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEE4D2D).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$_totalRows sản phẩm',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFEE4D2D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Danh sách sản phẩm
                  _products.isEmpty && !_isLoading
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 80,
                                  color: Colors.grey[300],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _query.isEmpty
                                      ? 'Không có sản phẩm nào'
                                      : 'Không tìm thấy sản phẩm',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (_query.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Thử tìm kiếm với từ khóa khác',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.all(8),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = _products[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () => _navigateToProductDetail(product.id),
                                  onAddToCart: product.isFlashSale
                                      ? null // Tắt nút thêm giỏ hàng nếu là Flash Sale
                                      : () => _navigateToProductDetail(product.id),
                                );
                              },
                              childCount: _products.length,
                            ),
                          ),
                        ),

                  // Loading indicator khi load thêm
                  if (_isLoading && _products.isNotEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Color(0xFFEE4D2D),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Loading ban đầu
                  if (_isLoading && _products.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFEE4D2D),
                        ),
                      ),
                    ),

                  // Thông báo hết sản phẩm
                  // if (_products.isNotEmpty && _currentPage >= _totalPages && !_isLoading)
                  //   SliverToBoxAdapter(
                  //     child: Padding(
                  //       padding: const EdgeInsets.symmetric(vertical: 20),
                  //       child: Center(
                  //         child: Column(
                  //           children: [
                  //             Icon(
                  //               Icons.check_circle_outline,
                  //               color: Colors.grey[400],
                  //               size: 32,
                  //             ),
                  //             const SizedBox(height: 8),
                  //             Text(
                  //               'Đã hiển thị tất cả $_totalRows sản phẩm',
                  //               style: TextStyle(
                  //                 color: Colors.grey[600],
                  //                 fontSize: 14,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //   ),

                  // Padding bottom
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 16),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Đã có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _loadProducts(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text(
                'Thử lại',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategory(IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to category
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chức năng $label đang phát triển'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.orange.shade50,
                  Colors.orange.shade100,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: const Color(0xFFEE4D2D), size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}