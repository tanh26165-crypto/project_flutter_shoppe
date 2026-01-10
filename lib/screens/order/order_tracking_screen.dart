import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project4/models/entities/history_shipment.dart';
import 'package:project4/models/entities/shipment.dart';
import '../../services/order_service.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrderService _orderService = OrderService();
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _orderService.trackOrder(widget.orderId);
      setState(() {
        _data = res["data"];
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

  String _getStatusText(int? status) {
    if (status == null) return 'Processing';
    switch (status) {
      case 0: return 'Shipper not assigned yet';
      case 1: return 'Shipper assigned';
      case 2: return 'Picking up';
      case 3: return 'Picked up';
      case 4: return 'Delivering';
      case 5: return 'Delivered successfully';
      case 6: return 'Delivery failed';
      case 7: return 'Cancelled';
      default: return 'Undefined';
    }
  }

  Color _getStatusColor(int? status) {
    if (status == null) return Colors.grey;
    switch (status) {
      case 0:
      case 1: return Colors.orange;
      case 2:
      case 3:
      case 4: return Colors.blue;
      case 5: return Colors.green;
      case 6:
      case 7: return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFEE4D2D))),
      );
    }

    if (_data == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFEE4D2D),
          title: const Text('Track Order'),
        ),
        body: const Center(child: Text('No shipping information found')),
      );
    }

    final shipment = _data!['shipment'] != null 
        ? Shipment.fromJson(_data!['shipment']) 
        : null;
    
    final shipper = _data!['shipper'];
    
    final List<HistoryShipment> history = _data!['historyShipment'] != null
        ? List<HistoryShipment>.from(
            (_data!['historyShipment']).map((x) => HistoryShipment.fromJson(x)))
        : [];

    final statusText = _data!['statusText'] ?? 'Processing';
    final address = _data!['address'];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Track Order'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Order status card
          _buildOrderStatusCard(shipment, statusText),
          const SizedBox(height: 8),

          // Delivery address
          if (address != null) _buildDeliveryAddress(address),
          if (address != null) const SizedBox(height: 8),

          // Shipment info (if available)
          if (shipment != null) _buildShipmentInfo(shipment, shipper),
          if (shipment != null) const SizedBox(height: 8),

          // Tracking timeline
          _buildTrackingTimeline(history),
        ],
      ),
    );
  }

  Widget _buildOrderStatusCard(Shipment? shipment, String statusText) {
    final status = shipment?.status;
    final deliveredAt = shipment?.deliveredAt;
    final pickedAt = shipment?.pickedAt;
    
    String? estimatedInfo;
    if (status == 4 && deliveredAt == null) {
      estimatedInfo = 'Delivering';
    } else if (status == 2 && pickedAt == null) {
      estimatedInfo = 'Picking up';
    } else if (deliveredAt != null) {
      estimatedInfo = 'Delivered: ${_formatDateTime(deliveredAt)}';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getStatusColor(status),
            _getStatusColor(status).withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(status),
              size: 48,
              color: _getStatusColor(status),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (estimatedInfo != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    estimatedInfo,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getStatusIcon(int? status) {
    if (status == null) return Icons.pending;
    switch (status) {
      case 0:
      case 1: return Icons.assignment_turned_in;
      case 2:
      case 3: return Icons.inventory_2;
      case 4: return Icons.local_shipping;
      case 5: return Icons.check_circle;
      case 6:
      case 7: return Icons.error;
      default: return Icons.info;
    }
  }

  Widget _buildDeliveryAddress(String address) {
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
              Text(
                'Delivery Address',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            address,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildShipmentInfo(Shipment shipment, dynamic shipper) {
    final shipmentId = shipment.shipmentID ?? '';
    final recipientName = shipment.recipientName;
    final recipientPhone = shipment.recipientPhone;
    final shippingFee = shipment.finalFee ?? shipment.shippingFee;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shipment ID
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.qr_code,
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
                      'Tracking number',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shipmentId,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: shipmentId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied tracking number')),
                  );
                },
              ),
            ],
          ),

          // Recipient info
          if (recipientName != null || recipientPhone != null) ...[
            const Divider(height: 24),
            Row(
              children: [
                Icon(Icons.person_outline, size: 20, color: Colors.grey.shade600),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (recipientName != null)
                        Text(
                          recipientName,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      if (recipientPhone != null)
                        Text(
                          recipientPhone,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          // Shipping fee
          if (shippingFee != null) ...[
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_atm, size: 20, color: Colors.grey.shade600),
                    const SizedBox(width: 12),
                    const Text('Shipping fee'),
                  ],
                ),
                Text(
                  '₫${shippingFee.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEE4D2D),
                  ),
                ),
              ],
            ),
          ],

          // Shipper info (if assigned)
          if (shipper != null) ...[
            const Divider(height: 24),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.orange.shade100,
                  child: const Icon(Icons.delivery_dining, color: Color(0xFFEE4D2D)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Delivery Driver',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shipper['fullName'] ?? 'Shipper',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                      if (shipper['phone'] != null)
                        Text(
                          shipper['phone'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (shipper['phone'] != null)
                  IconButton(
                    icon: const Icon(Icons.phone, color: Color(0xFFEE4D2D)),
                    onPressed: () {
                      // TODO: Call shipper
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gọi cho ${shipper['fullName']}')),
                      );
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(List<HistoryShipment> history) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        color: Colors.white,
        child: Center(
          child: Column(
            children: [
              Icon(Icons.info_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'No shipping history yet',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'Shipping History',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              final isFirst = index == 0;
              final isLast = index == history.length - 1;

              return _buildTimelineItem(
                item,
                isFirst: isFirst,
                isLast: isLast,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    HistoryShipment item, {
    required bool isFirst,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          SizedBox(
            width: 40,
            child: Column(
              children: [
                // Top line
                if (!isFirst)
                  Container(
                    width: 2,
                    height: 20,
                    color: Colors.grey.shade300,
                  ),
                // Circle
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isFirst ? const Color(0xFFEE4D2D) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isFirst ? const Color(0xFFEE4D2D) : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                ),
                // Bottom line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.description ?? 'No description',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                      color: isFirst ? Colors.black : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDateTime(item.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'No time information';
    
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) {
          return 'Just now';
        }
        return '${diff.inMinutes} minutes ago';
      }
      return '${diff.inHours} hours ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    }
    
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}