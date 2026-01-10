import 'package:flutter/material.dart';
import 'package:project4/models/entities/refund_request.dart';
import 'package:project4/services/image_helper.dart';
import '../../services/refund_service.dart';
import '../../models/modelViews/order_view.dart';

class RefundDetailScreen extends StatefulWidget {
  final String orderId;

  const RefundDetailScreen({super.key, required this.orderId});

  @override
  State<RefundDetailScreen> createState() => _RefundDetailScreenState();
}

class _RefundDetailScreenState extends State<RefundDetailScreen> {
  final RefundService _refundService = RefundService();

  bool _loading = true;
  OrderView? _order;
  RefundRequest? _refund;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _refundService.getRefundDetail(widget.orderId);

      setState(() {
        _order = OrderView.fromJson(res['order']);
        _refund = RefundRequest.fromJson(res['refunds']); // Shopee: 1 đơn = 1 refund
        _loading = false;
      });
    } catch (e) {
      _loading = false;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  // ================= STATUS =================

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'SHOP_REJECTED':
      case 'REJECTED':
        return Colors.red;
      case 'ADMIN_PROCESSING':
        return Colors.blue;
      case 'REFUNDED':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'PENDING':
        return 'Waiting for the shop to process';
      case 'SHOP_REJECTED':
        return 'Shop rejected the refund';
      case 'ADMIN_PROCESSING':
        return 'Admin is processing';
      case 'REFUNDED':
        return 'Refunded successfully';
      case 'REJECTED':
        return 'Request rejected';
      default:
        return 'Undefined';
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'PENDING':
        return Icons.hourglass_top;
      case 'REFUNDED':
        return Icons.check_circle;
      case 'REJECTED':
      case 'SHOP_REJECTED':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_refund == null || _order == null) {
      return const Scaffold(
        body: Center(child: Text('Refund information not found')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Refund Details'),
        backgroundColor: const Color(0xFFEE4D2D),
      ),
      body: ListView(
        children: [
          _buildStatus(),
          _buildTimeline(),
          _buildRefundInfo(),
          _buildProducts(),
          if (_refund!.evidence != null) _buildEvidence(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ================= WIDGETS =================

  Widget _buildStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: _statusColor(_refund!.status).withOpacity(0.15),
            child: Icon(
              _statusIcon(_refund!.status),
              color: _statusColor(_refund!.status),
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusText(_refund!.status),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _statusColor(_refund!.status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Processing timeline',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _timelineItem('Send refund request', _refund!.createdAt),
          if (_refund!.processDate != null)
            _timelineItem('Shop processing', _refund!.processDate!),
          if (_refund!.adminApprovedAt != null)
            _timelineItem('Admin approved', _refund!.adminApprovedAt!),
          if (_refund!.adminRejectedAt != null)
            _timelineItem('Admin rejected', _refund!.adminRejectedAt!),
          if (_refund!.shopRejectedAt != null)
            _timelineItem('Shop rejected', _refund!.shopRejectedAt!),
        ],
      ),
    );
  }

  Widget _timelineItem(String text, DateTime time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
          Text(_formatDate(time),
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildRefundInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Refund information',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _infoRow('Refund amount', '₫${_refund!.amount!.toStringAsFixed(0)}'),
          _infoRow('Method', _refund!.refundMethod ?? '---'),
          _infoRow('Refund type', _refund!.refundType ?? '---'),
          _infoRow('Reason', _refund!.reason),
        ],
      ),
    );
  }

  Widget _buildProducts() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      color: Colors.white,
      child: Column(
        children: _order!.items.map((item) {
          return ListTile(
            leading: item.productVariantImage != null
                ? Image.network(normalizeImageUrl(item.productVariantImage!), width: 50)
                : const Icon(Icons.image),
            title: Text(item.productVariantName),
            subtitle: Text('x${item.quantity}'),
            trailing: Text(
              '₫${item.unitFinalPrice.toStringAsFixed(0)}',
              style: const TextStyle(color: Color(0xFFEE4D2D)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEvidence() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Evidence',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Image.network(
            normalizeImageUrl(_refund!.evidence),
            fit: BoxFit.cover,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}