import 'package:flutter/material.dart';
import 'package:project4/models/dto/Res/product_view_home.dart';
import 'package:project4/screens/product_detail.dart';
import 'package:project4/services/product_service.dart';
import 'package:project4/widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ProductService _productService = ProductService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  String _query = '';
  List<ProductViewHome> _products = [];
  List<String> _searchHistory = [];
  List<String> _hotKeywords = [
    'iPhone 15',
    'Samsung Galaxy',
    'Laptop Gaming',
    'Tai nghe',
    'Đồng hồ thông minh',
    'Áo thun',
    'Giày sneaker',
    'Balo',
  ];

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalRows = 0;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isSearching = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery;
    _query = widget.initialQuery;
    
    if (_query.isNotEmpty) {
      _isSearching = true;
      _loadProducts();
    }
    
    _scrollController.addListener(_onScroll);
    _loadSearchHistory();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _currentPage < _totalPages) {
        _loadMoreProducts();
      }
    }
  }

  Future<void> _loadSearchHistory() async {
    // TODO: Load from SharedPreferences
    setState(() {
      _searchHistory = [
        'MacBook Pro',
        'iPad Air',
        'AirPods Pro',
      ];
    });
  }

  Future<void> _saveToHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    setState(() {
      _searchHistory.remove(query);
      _searchHistory.insert(0, query);
      if (_searchHistory.length > 10) {
        _searchHistory = _searchHistory.sublist(0, 10);
      }
    });
    // TODO: Save to SharedPreferences
  }

  void _clearHistory() {
    setState(() {
      _searchHistory.clear();
    });
    // TODO: Clear from SharedPreferences
  }

  Future<void> _loadProducts({bool refresh = false}) async {
    if (_isLoading || _query.trim().isEmpty) return;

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
        // query: _query.trim(),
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
    if (_isLoading || _query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _productService.fetchProductsWithPagination(
        page: _currentPage + 1,
        // query: _query.trim(),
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
            content: Text('Lỗi khi tải thêm: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;

    setState(() {
      _query = query.trim();
      _isSearching = true;
    });

    _saveToHistory(query.trim());
    _searchFocusNode.unfocus();
    _loadProducts(refresh: true);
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          autofocus: widget.initialQuery.isEmpty,
          style: const TextStyle(fontSize: 14),
          textInputAction: TextInputAction.search,
          onSubmitted: _performSearch,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: 'Tìm kiếm sản phẩm...',
            hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Color(0xFFEE4D2D)),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _isSearching = false;
                        _products = [];
                      });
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
          TextButton(
            onPressed: () => _performSearch(_searchController.text),
            child: const Text(
              'Tìm',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isSearching ? _buildSearchResults() : _buildSearchSuggestions(),
    );
  }

  Widget _buildSearchSuggestions() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lịch sử tìm kiếm
          if (_searchHistory.isNotEmpty) ...[
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Lịch sử tìm kiếm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearHistory,
                        child: const Text(
                          'Xóa tất cả',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFFEE4D2D),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _searchHistory.map((keyword) {
                      return InkWell(
                        onTap: () {
                          _searchController.text = keyword;
                          _performSearch(keyword);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.history,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                keyword,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF333333),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Từ khóa hot
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(
                      Icons.local_fire_department,
                      color: Color(0xFFEE4D2D),
                      size: 20,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Tìm kiếm phổ biến',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _hotKeywords.asMap().entries.map((entry) {
                    final index = entry.key;
                    final keyword = entry.value;
                    return InkWell(
                      onTap: () {
                        _searchController.text = keyword;
                        _performSearch(keyword);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: index < 3
                              ? const Color(0xFFEE4D2D).withOpacity(0.1)
                              : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(4),
                          border: index < 3
                              ? Border.all(
                                  color: const Color(0xFFEE4D2D).withOpacity(0.3),
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (index < 3)
                              Container(
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEE4D2D),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            if (index < 3) const SizedBox(width: 6),
                            Text(
                              keyword,
                              style: TextStyle(
                                fontSize: 13,
                                color: index < 3
                                    ? const Color(0xFFEE4D2D)
                                    : const Color(0xFF333333),
                                fontWeight:
                                    index < 3 ? FontWeight.w500 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_hasError) {
      return _buildErrorView();
    }

    return RefreshIndicator(
      onRefresh: () => _loadProducts(refresh: true),
      color: const Color(0xFFEE4D2D),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Header kết quả tìm kiếm
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.search,
                    color: Color(0xFFEE4D2D),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kết quả tìm kiếm cho "$_query"',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_products.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEE4D2D).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$_totalRows',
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

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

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
                        const Text(
                          'Không tìm thấy sản phẩm nào',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Thử tìm kiếm với từ khóa khác',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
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
                              ? null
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

          // Padding bottom
          const SliverToBoxAdapter(
            child: SizedBox(height: 16),
          ),
        ],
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
              'Đã xảy ra lỗi',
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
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
}