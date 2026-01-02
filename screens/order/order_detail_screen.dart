import 'package:flutter/material.dart';
import 'package:project4/models/modelViews/order_view.dart';
import 'package:project4/screens/order/refund_detai_screen.dart';
import 'package:project4/services/image_helper.dart';
import 'package:project4/services/refund_service.dart';
import '../../services/order_service.dart';

import 'order_tracking_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderService _orderService = OrderService();
  final RefundService _refundService = RefundService();
  
  OrderView? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _orderService.getOrderDetail(widget.orderId);
      setState(() {
        _order = OrderView.fromJson(res['data'] ?? {});
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0: return Colors.red;
      case 1: return Colors.orange;
      case 2: return Colors.blue;
      case 3: return Colors.purple;
      case 4: return Colors.grey;
      case 5: return Colors.green;
      case 6: return Colors.red;
      case 7: return Colors.orange;
      case 8: return Colors.teal;
      default: return Colors.grey;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0: return 'Chờ thanh toán';
      case 1: return 'Chờ xác nhận';
      case 2: return 'Đang chuẩn bị';
      case 3: return 'Đang giao';
      case 4: return 'Đã hủy';
      case 5: return 'Hoàn thành';
      case 6: return 'Giao thất bại';
      case 7: return 'Yêu cầu hoàn tiền';
      case 8: return 'Đã hoàn tiền';
      default: return 'Không xác định';
    }
  }

  void _handleCancelOrder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy đơn hàng'),
        content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Call API to cancel order
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã hủy đơn hàng')),
              );
            },
            child: const Text('Hủy đơn', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handlePayNow() {
    // TODO: Navigate to payment screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chuyển đến thanh toán')),
    );
  }

  void _handleContactShop() {
    // TODO: Navigate to chat with shop
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mở chat với Shop')),
    );
  }

  void _handleReorder() {
    // TODO: Add items to cart
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã thêm sản phẩm vào giỏ hàng')),
    );
  }

  void _handleReview() {
    // TODO: Navigate to review screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mở trang đánh giá')),
    );
  }

  void _handleRefund() {
    // TODO: Navigate to refund request screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Yêu cầu hoàn tiền')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFEE4D2D))),
      );
    }

    if (_order == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFEE4D2D),
          title: const Text('Chi tiết đơn hàng'),
        ),
        body: const Center(child: Text('Không tìm thấy đơn hàng')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: Text('Đơn hàng #${_order!.orderId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              // TODO: Navigate to help
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                // Status bar
                _buildStatusBar(),
                const SizedBox(height: 8),

                // Delivery address
                _buildDeliveryAddress(),
                const SizedBox(height: 8),

                // Shop info
                _buildShopInfo(),
                const SizedBox(height: 8),

                // Products
                _buildProductsList(),
                const SizedBox(height: 8),

                // Payment summary
                _buildPaymentSummary(),
                const SizedBox(height: 8),

                // Order info
                _buildOrderInfo(),
                const SizedBox(height: 80),

                _buildRefundStatusCard(),
                const SizedBox(height: 8),

              ],
            ),
          ),

          // Bottom action buttons
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(_order!.status).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(_order!.status),
              color: _getStatusColor(_order!.status),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusText(_order!.status),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(_order!.status),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getStatusDescription(_order!.status),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          if (_order!.status == 3) // SHIPPING
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(orderId: widget.orderId),
                  ),
                );
              },
              child: const Text('Theo dõi'),
            ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(int status) {
    switch (status) {
      case 0: return Icons.payment;
      case 1: return Icons.pending;
      case 2: return Icons.inventory_2;
      case 3: return Icons.local_shipping;
      case 4: return Icons.cancel;
      case 5: return Icons.check_circle;
      case 6: return Icons.error;
      case 7: return Icons.cached;
      case 8: return Icons.check_circle_outline;
      default: return Icons.info;
    }
  }

  String _getStatusDescription(int status) {
    switch (status) {
      case 0: return 'Vui lòng thanh toán đơn hàng';
      case 1: return 'Đơn hàng đang chờ Shop xác nhận';
      case 2: return 'Shop đang chuẩn bị hàng';
      case 3: return 'Đơn hàng đang được giao đến bạn';
      case 4: return 'Đơn hàng đã bị hủy';
      case 5: return 'Đơn hàng đã được giao thành công';
      case 6: return 'Giao hàng thất bại';
      case 7: return 'Đang xử lý yêu cầu hoàn tiền';
      case 8: return 'Đã hoàn tiền thành công';
      default: return '';
    }
  }

  Widget _buildDeliveryAddress() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.location_on, color: Color(0xFFEE4D2D), size: 20),
              SizedBox(width: 8),
              Text('Địa chỉ nhận hàng', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _order!.buyerName,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Địa chỉ: ${_order!.buyerName}', // TODO: Add actual address field
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildShopInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.store, color: Color(0xFFEE4D2D)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _order!.shopName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              // TODO: Navigate to shop
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    return Container(
      color: Colors.white,
      child: Column(
        children: _order!.items.map((item) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    image: item.productVariantImage != null
                        ? DecorationImage(
                            image: NetworkImage(normalizeImageUrl(item.productVariantImage)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: item.productVariantImage == null
                      ? Icon(Icons.image, size: 40, color: Colors.grey.shade400)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productVariantName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'x${item.quantity}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (item.unitPrice != item.unitFinalPrice) ...[
                            Text(
                              '₫${item.unitPrice.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            '₫${item.unitFinalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEE4D2D),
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
        }).toList(),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final subtotal = _order!.items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final discount = _order!.discounts.fold<double>(
      0,
      (sum, d) => sum + d.discountValue,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          _buildPaymentRow('Tổng tiền hàng', subtotal),
          _buildPaymentRow('Phí vận chuyển', _order!.shippingFee),
          if (_order!.discounts.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...(_order!.discounts.map((d) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.local_offer, size: 14, color: Colors.orange.shade700),
                        const SizedBox(width: 6),
                        Text(
                          d.couponCode,
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    Text(
                      '-₫${d.discountValue.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 13, color: Colors.orange.shade700),
                    ),
                  ],
                ),
              );
            }).toList()),
          ],
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng thanh toán',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Text(
                '₫${_order!.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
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

  Widget _buildPaymentRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Text(
            '₫${amount.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin đơn hàng',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Mã đơn hàng', _order!.orderId),
          _buildInfoRow('Thời gian đặt hàng', _formatDate(_order!.orderDate)),
          _buildInfoRow('Phương thức thanh toán', _order!.paymentMethod),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: _buildActionButtons(),
        ),
      ),
    );
  }

  List<Widget> _buildActionButtons() {
    List<Widget> buttons = [];
    final status = _order!.status;

    switch (status) {
      case 0: // UNPAID
        buttons.addAll([
          Expanded(
            child: OutlinedButton(
              onPressed: _handleCancelOrder,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: const Text('Hủy đơn'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _handlePayNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
              child: const Text('Thanh toán'),
            ),
          ),
        ]);
        break;

      case 1: // PENDING
      case 2: // PREPARING
        buttons.addAll([
          Expanded(
            child: OutlinedButton(
              onPressed: _handleContactShop,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: const Text('Liên hệ Shop'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: _handleCancelOrder,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
              child: const Text('Hủy đơn'),
            ),
          ),
        ]);
        break;

      case 3: // SHIPPING
        buttons.add(
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(orderId: widget.orderId),
                  ),
                );
              },
              icon: const Icon(Icons.local_shipping_outlined),
              label: const Text('Theo dõi đơn hàng'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        );
        break;

      case 4: // CANCELLED
      case 6: // DELIVERY_FAILED
      case 8: // REFUNDED
        buttons.add(
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _handleReorder,
              icon: const Icon(Icons.refresh),
              label: const Text('Mua lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        );
        break;

      case 5: // COMPLETED
        buttons.addAll([
          Expanded(
            child: OutlinedButton(
              onPressed: _handleReorder,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: const Text('Mua lại'),
            ),
          ),
          const SizedBox(width: 12),
          if (_order!.canRequestRefund) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: _handleRefund,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: const BorderSide(color: Colors.orange),
                ),
                child: const Text('Hoàn tiền'),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: ElevatedButton(
              onPressed: _handleReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
              child: const Text('Đánh giá'),
            ),
          ),
        ]);
        break;
        case 7: // YÊU CẦU HOÀN TIỀN
  buttons.add(
    Expanded(
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RefundDetailScreen(orderId: _order!.orderId),
            ),
          );
        },
        child: const Text('Xem yêu cầu hoàn tiền'),
      ),
    ),
  );
    }

    return buttons;
  }

  Widget _buildRefundStatusCard() {
  // CASE 1: Được phép yêu cầu hoàn tiền → luôn hiển thị
  if (_order!.canRequestRefund) {
    return _refundCard(
      title: 'Trả hàng / Hoàn tiền',
      subtitle: 'Bạn có thể gửi yêu cầu hoàn tiền',
      isCompleted: false,
    );
  }

  // CASE 2: Không cho yêu cầu → check xem có refund tồn tại không
  return FutureBuilder<Map<String, dynamic>?>(
    future: _refundService.getRefundDetail(_order!.orderId),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const SizedBox.shrink(); // không nhấp nháy loading
      }

      if (!snapshot.hasData || snapshot.data == null) {
        return const SizedBox.shrink(); // ❌ không có refund → ẩn
      }

      final data = snapshot.data!;
      final refund = data['refunds'];
      final status = refund['status'];

      final bool isCompleted = status == 'REFUNDED';

      return _refundCard(
        title: 'Trả hàng / Hoàn tiền',
        subtitle: isCompleted
            ? 'Hoàn tiền thành công'
            : 'Đang xử lý yêu cầu hoàn tiền',
        isCompleted: isCompleted,
      );
    },
  );
}
Widget _refundCard({
  required String title,
  required String subtitle,
  required bool isCompleted,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(16),
    color: Colors.white,
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isCompleted
                ? Colors.green.shade50
                : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.cached,
            color: isCompleted ? Colors.green : Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    RefundDetailScreen(orderId: _order!.orderId),
              ),
            );
          },
          child: const Text('Xem chi tiết'),
        ),
      ],
    ),
  );
}
}