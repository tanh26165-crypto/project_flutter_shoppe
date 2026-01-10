import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project4/constants/order_status.dart';
import 'package:project4/models/modelViews/order_item_view.dart';
import 'package:project4/screens/cart_screen.dart';
import 'package:project4/screens/order/order_detail_screen.dart';
import 'package:project4/screens/order/order_tracking_screen.dart';
import 'package:project4/screens/order/refund_request_screen.dart';
import 'package:project4/screens/payment/webview_flutter.dart';
import 'package:project4/services/checkout_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/order_service.dart';

class OrdersScreen extends StatefulWidget {
  final int initialTab;

  const OrdersScreen({super.key, this.initialTab = 0});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderService _orderService = OrderService();
  final CheckoutService _checkoutService = CheckoutService();

  bool _loading = false;
  int _page = 1;
  bool _hasMore = true;

  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: OrderStatusString.tabs.length,
      vsync: this,
      initialIndex: widget.initialTab,
    );

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      _reload();
    });

    _loadOrders();
  }

  Future<void> _reload() async {
    setState(() {
      _orders.clear();
      _page = 1;
      _hasMore = true;
    });
    await _loadOrders();
  }

  Future<void> _loadOrders() async {
    if (_loading || !_hasMore) return;

    setState(() => _loading = true);

    final status = OrderStatusString.tabs[_tabController.index];

    final res = await _orderService.getOrders(status: status, page: _page);

    final List list = res['orders'] ?? [];

    setState(() {
      _orders.addAll(list);
      _hasMore = list.isNotEmpty;
      _page++;
      _loading = false;
    });
  }

  // Action handlers
  void _handlePayNow(String orderId) async {
    if (orderId.isEmpty) return;
    final result = await _checkoutService.continuePayment(orderId);

    if (result['statusCode'] != null) {
      final statusCode = result['statusCode'] as int;
      final errorMsg = result['message'] ?? 'Lỗi không xác định';

      if (statusCode == 409) {
        // CHECKOUT_USED - Token already used, quay lại checkout để lấy token mới
        _showErrorDialogWithAction(
          'Phiên thanh toán đã được sử dụng',
          errorMsg,
          actionText: 'Quay lại',
          onAction: () {
            Navigator.of(context).pop(); // Close error dialog
            Navigator.of(
              context,
            ).pop(); // Back to checkout screen (trigger new token)
          },
        );
      } else if (statusCode == 410) {
        // CHECKOUT_EXPIRED - Token hết hạn
        _showErrorDialogWithAction(
          'Phiên thanh toán hết hạn',
          errorMsg,
          actionText: 'Quay lại',
          onAction: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        );
      } else if (statusCode == 403) {
        // Invalid token for user
        _showErrorDialog('Token không hợp lệ cho người dùng này');
      } else {
        _showErrorDialog(errorMsg);
      }
      return;
    }

    if (result['success'] == true) {
      if (result['url'] != null) {
        final paymentUrl = result['url'] as String;
        final returnUrl = 'vnpay-return'; // Extract from your returnUrl

        // Navigate to WebView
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
    } else {
      _showErrorDialog(result['message'] ?? 'Lỗi thanh toán');
    }

    if (result['paymentUrl'] != null) {
      final paymentUrl = result['paymentUrl'] as String;
      // TODO: Navigate to payment screen
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Thanh toán đơn hàng #$orderId')));
    }
  }

  void _handleCancelOrder(String orderId) {
    final TextEditingController reasonController =
        TextEditingController(); // Controller cho lý do hủy

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to cancel this order?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for cancellation',
                hintText: 'Enter reason',
                border: OutlineInputBorder(),
              ),
              maxLines: 2, // Cho phép nhập tối đa 2 dòng
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              final String reason = reasonController.text.trim();

              // Kiểm tra người dùng đã nhập lý do chưa
              if (reason.isEmpty) {
                _showErrorDialog('Please enter the reason for canceling the order');
                return;
              }

              Navigator.pop(context); // Đóng dialog
              final result = await _checkoutService.cancelOrder(
                orderId,
                reason,
              ); // Gửi lý do cùng request

              if (result['success'] != true) {
                _showErrorDialog(result['message'] ?? 'Order cancellation error');
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Order has been canceled #$orderId')),
              );
              _reload(); // Tải lại danh sách đơn hàng
            },
            child: const Text('Cancel order', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handleContactShop(String orderId) {
    // TODO: Navigate to chat with shop
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Open chat with the shop')));
  }

  void _handleTrackOrder(String orderId) {
    // TODO: Navigate to tracking screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: orderId)),
    );
  }

  Future<void> _handleReorder(String orderId) async {
    try {
      // 1️⃣ Gọi API reorder
      final res = await _checkoutService.reOrder(orderId);

      final bool success = res['success'] == true;
      final List addedItems = res['addedItems'] ?? [];
      final List outOfStockItems = res['outOfStockItems'] ?? [];

      // 2️⃣ TẤT CẢ đều hết hàng
      if (addedItems.isEmpty && outOfStockItems.isNotEmpty) {
        _showInfoDialog(
          title: 'Cannot repurchase',
          content: 'All the products in this order are out of stock.',
        );
        return;
      }

      // 3️⃣ Có thêm được ít nhất 1 sản phẩm
      if (addedItems.isNotEmpty) {
        _showReorderResultDialog(
          addedItems: addedItems,
          outOfStockItems: outOfStockItems,
        );
        return;
      }

      // 4️⃣ Fallback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Cannot repurchase')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('There was an error, please try again')),
      );
    }
  }

  void _showReorderResultDialog({
    required List addedItems,
    required List outOfStockItems,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reorder'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (addedItems.isNotEmpty) ...[
                  const Text(
                    '✔ Products added:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...addedItems.map((e) => Text('- ${e['productName'] ?? ''}')),
                  const SizedBox(height: 12),
                ],
                if (outOfStockItems.isNotEmpty) ...[
                  const Text(
                    '✖ Products out of stock:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...outOfStockItems.map(
                    (e) => Text('- ${e['productName'] ?? ''}'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop(); // đóng dialog
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
              },
              child: const Text('View cart'),
            ),
          ],
        );
      },
    );
  }

  void _showInfoDialog({required String title, required String content}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _handleRefund(String orderId) {
    try {
      // Lấy đơn hàng dựa trên orderId
      final order = _orders.firstWhere((order) => order['orderId'] == orderId);
      final itemsJson = order['items'] ?? [];

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RefundRequestScreen(
            orderId: orderId,
            // Chuyển đổi từng phần tử từ Map sang OrderItemView
            orderItems: List<OrderItemView>.from(
              itemsJson.map((item) => OrderItemView.fromJson(item)),
            ),
          ),
        ),
      );
    } catch (e) {
      print('Error processing refund: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot get order information')),
      );
    }
  }

  void _handleReview(String orderId, int? variantId) {
    // TODO: Navigate to review screen
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Review order #$orderId')));
  }

  void _showPaymentUrlDialog(String url) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Link thanh toán'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vui lòng mở link sau để thanh toán:'),
            SizedBox(height: 16),
            SelectableText(
              url,
              style: TextStyle(fontSize: 12, color: Colors.blue),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Copy to clipboard
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Đã copy link thanh toán')),
              );
            },
            child: Text('Copy'),
          ),
          TextButton(
            onPressed: () async {
              // Thử mở lại
              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                print('Still cannot launch: $e');
              }
            },
            child: Text('Mở'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showPaymentPendingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Waiting for payment'),
        content: Text(
          'Please complete the payment on the VNPay page.\n\nAfter payment is completed, you will be redirected back to the app.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Back to previous screen
            },
            child: Text('Close'),
          ),
        ],
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Waiting for payment'),
            Tab(text: 'Waiting for pickup'),
            Tab(text: 'In delivery'),
            Tab(text: 'Delivered'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(
          OrderStatusString.tabs.length,
          (_) => _buildOrderList(),
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    if (_orders.isEmpty && _loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFEE4D2D)),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No orders yet',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scroll) {
        if (scroll.metrics.pixels >= scroll.metrics.maxScrollExtent - 100) {
          _loadOrders();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _orders.length + (_loading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _orders.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFEE4D2D)),
              ),
            );
          }

          final order = _orders[index];
          return _buildOrderCard(order);
        },
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final orderId = order['orderId'] as String;
    final status = order['status'] as int;
    final itemCount = (order['items'] as List?)?.length ?? 0;
    final canRequestRefund = order['canRequestRefund'] == true;
    final variantId = order['items']?[0]?['productVariantId'] as int?;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: orderId),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Shop name + Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.store,
                      size: 16,
                      color: Color(0xFFEE4D2D),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order['shopName'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      order['statusText'] ?? '',
                      style: TextStyle(
                        color: _getStatusColor(status),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body: Order info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product count
                  Row(
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$itemCount products',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Total amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:', style: TextStyle(fontSize: 13)),
                      Text(
                        '₫${order['totalAmount']}',
                        style: const TextStyle(
                          color: Color(0xFFEE4D2D),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer: Action buttons based on status
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade100)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: _buildActionButtons(
                  status,
                  orderId,
                  canRequestRefund,
                  variantId,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.red; // UNPAID
      case 1:
        return Colors.orange; // PENDING
      case 2:
        return Colors.blue; // PREPARING
      case 3:
        return Colors.purple; // SHIPPING
      case 4:
        return Colors.grey; // CANCELLED
      case 5:
        return Colors.green; // COMPLETED
      case 6:
        return Colors.red; // DELIVERY_FAILED
      case 7:
        return Colors.orange; // REFUND_REQUEST
      case 8:
        return Colors.teal; // REFUNDED
      default:
        return Colors.grey;
    }
  }

  List<Widget> _buildActionButtons(
    int status,
    String orderId,
    bool canRequestRefund,
    int? variantId,
  ) {
    List<Widget> buttons = [];

    switch (status) {
      case 0: // UNPAID
        buttons.addAll([
          _buildSecondaryButton(
            'Cancel order',
            Icons.close,
            () => _handleCancelOrder(orderId),
          ),
          const SizedBox(width: 8),
          _buildPrimaryButton(
            'Pay now',
            Icons.payment,
            () => _handlePayNow(orderId),
          ),
        ]);
        break;

      case 1: // PENDING
        buttons.addAll([
          _buildSecondaryButton(
            'Cancel order',
            Icons.close,
            () => _handleCancelOrder(orderId),
          ),
        ]);
        break;

      case 2: // PREPARING
        buttons.addAll([
          _buildSecondaryButton(
            'Contact Shop',
            Icons.chat_bubble_outline,
            () => _handleContactShop(orderId),
          ),
          const SizedBox(width: 8),
          _buildSecondaryButton(
            'Cancel order',
            Icons.close,
            () => _handleCancelOrder(orderId),
          ),
        ]);
        break;

      case 3: // SHIPPING
        buttons.add(
          _buildPrimaryButton(
            'Track order',
            Icons.local_shipping_outlined,
            () => _handleTrackOrder(orderId),
          ),
        );
        break;

      case 4: // CANCELLED
        buttons.add(
          _buildSecondaryButton(
            'Reorder',
            Icons.refresh,
            () => _handleReorder(orderId),
          ),
        );
        break;

      case 5: // COMPLETED
        buttons.addAll([
          _buildSecondaryButton(
            'Reorder',
            Icons.refresh,
            () => _handleReorder(orderId),
          ),
          const SizedBox(width: 8),
          if (canRequestRefund) ...[
            _buildSecondaryButton(
              'Refund',
              Icons.cached,
              () => _handleRefund(orderId),
            ),
            const SizedBox(width: 8),
          ],
          _buildPrimaryButton(
            'Review',
            Icons.star_outline,
            () => _handleReview(orderId, variantId),
          ),
        ]);
        break;

      case 6: // DELIVERY_FAILED
        buttons.add(
          _buildSecondaryButton(
            'Reorder',
            Icons.refresh,
            () => _handleReorder(orderId),
          ),
        );
        break;

      case 7: // REFUND_REQUEST
        buttons.add(
          _buildSecondaryButton(
            'Track order',
            Icons.local_shipping_outlined,
            () => _handleTrackOrder(orderId),
          ),
        );
        break;

      case 8: // REFUNDED
        buttons.add(
          _buildSecondaryButton(
            'Reorder',
            Icons.refresh,
            () => _handleReorder(orderId),
          ),
        );
        break;
    }

    return buttons;
  }

  Widget _buildPrimaryButton(String label, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 13)),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        elevation: 0,
      ),
    );
  }

  Widget _buildSecondaryButton(
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 13)),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.grey.shade700,
        side: BorderSide(color: Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
