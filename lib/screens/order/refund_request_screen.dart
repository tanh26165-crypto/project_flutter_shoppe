// ============================================
// FILE: lib/screens/order/refund_request_screen.dart
// ============================================
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project4/models/modelViews/order_item_view.dart';
import 'package:project4/services/refund_service.dart';
import 'dart:io';
import '../../services/order_service.dart';

class RefundRequestScreen extends StatefulWidget {
  final String orderId;
  final List<OrderItemView> orderItems;

  const RefundRequestScreen({
    super.key,
    required this.orderId,
    required this.orderItems,
  });

  @override
  State<RefundRequestScreen> createState() => _RefundRequestScreenState();
}

class _RefundRequestScreenState extends State<RefundRequestScreen> {
  final OrderService _orderService = OrderService();
  final RefundService _refundService = RefundService();
  final ImagePicker _picker = ImagePicker();
  final Map<int, int> _refundQuantities = {}; // orderItemId -> quantity

  final TextEditingController _reasonController = TextEditingController();
  final Map<int, bool> _selectedItems = {}; // orderItemId -> selected
  final List<File> _images = [];

  bool _loading = false;
  String? _errorMessage;

  final List<String> _refundReasons = [
    'The product does not match the description',
    'The product is damaged/broken',
    'The product is missing accessories',
    'Received the wrong product',
    'Poor product quality',
    'Other (please specify reason)',
  ];

  String? _selectedReason;

  @override
  void initState() {
    super.initState();
    for (var item in widget.orderItems) {
      _selectedItems[item.orderItemId] = true;
      _refundQuantities[item.orderItemId] = 1;
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();

      if (pickedFiles.isNotEmpty) {
        setState(() {
          for (var file in pickedFiles) {
            if (_images.length < 5) {
              _images.add(File(file.path));
            }
          }
        });

        if (pickedFiles.length + _images.length > 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You can select up to 5 photos')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Image selection error: $e')));
    }
  }

  Future<void> _takePicture() async {
    if (_images.length >= 5) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('You have reached the limit of 5 photos')));
      return;
    }

    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

      if (photo != null) {
        setState(() {
          _images.add(File(photo.path));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error taking picture: $e')));
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  bool _validateForm() {
    setState(() => _errorMessage = null);

    // Check if any item is selected
    final hasSelectedItem = _selectedItems.values.any((selected) => selected);
    if (!hasSelectedItem) {
      setState(() => _errorMessage = 'Please select at least 1 product');
      return false;
    }

    // Check reason
    if (_selectedReason == null || _selectedReason!.isEmpty) {
      setState(() => _errorMessage = 'Please select a refund reason');
      return false;
    }
    for (var item in widget.orderItems) {
      if (_selectedItems[item.orderItemId] == true) {
        final qty = _refundQuantities[item.orderItemId] ?? 0;
        if (qty <= 0 || qty > item.quantity) {
          setState(() => _errorMessage =
              'Invalid refund quantity for ${item.productVariantName}');
          return false;
        }
      }
    }

    // Check custom reason
    if (_selectedReason == _refundReasons.last &&
        _reasonController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter a detailed reason');
      return false;
    }

    // Check images
    if (_images.isEmpty) {
      setState(
        () => _errorMessage = 'Please upload at least 1 evidence image',
      );
      return false;
    }

    return true;
  }

  Future<void> _submitRefund() async {
    if (!_validateForm()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorMessage!)));
      return;
    }

    setState(() => _loading = true);

    try {
      // Get selected item IDs
      final selectedItemIds = _selectedItems.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      // Prepare reason text
      String reasonText = _selectedReason!;
      if (_selectedReason == _refundReasons.last) {
        reasonText = _reasonController.text.trim();
      }

      // TODO: Upload images and get URLs
      // final imageUrls = await _uploadImages(_images);

      // TODO: Call API to create refund request
      final refundItems = _selectedItems.entries
    .where((e) => e.value)
    .map((e) => {
          "itemId": e.key,
          "quantity": _refundQuantities[e.key],
        })
    .toList();

      var result = await _refundService.uploadRefund(
        orderId: widget.orderId,
        reason: reasonText,
        items: jsonEncode(refundItems), // ⭐ QUAN TRỌNG
        files: await Future.wait(
          _images.map((file) => MultipartFile.fromPath('files', file.path)),
        ),
      );

      setState(() => _loading = false);
      var success = result['success'] as bool;
      if (!success) {
        throw Exception(result['message'] ?? 'Failed to submit refund request');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully submitted refund request')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  double _calculateRefundAmount() {
    double total = 0;
    for (var item in widget.orderItems) {
      if (_selectedItems[item.orderItemId] == true) {
        total += item.finalPrice * (_refundQuantities[item.orderItemId] ?? 1);
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Yêu cầu hoàn tiền'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                // Order info
                _buildOrderInfo(),
                const SizedBox(height: 8),

                // Select products
                _buildProductSelection(),
                const SizedBox(height: 8),

                // Reason selection
                _buildReasonSelection(),
                const SizedBox(height: 8),

                // Image upload
                _buildImageUpload(),
                const SizedBox(height: 8),

                // Refund amount summary
                _buildRefundSummary(),
                const SizedBox(height: 80),
              ],
            ),
          ),

          // Submit button
          _buildSubmitButton(),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long,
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
                      'Order',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${widget.orderId}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline, size: 16, color: Color(0xFFEE4D2D)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Please select the products you want to return and provide all necessary information',
                    style: TextStyle(fontSize: 12, color: Color(0xFFEE4D2D)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSelection() {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Select products to refund',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          ...widget.orderItems.map((item) {
            final isSelected = _selectedItems[item.orderItemId] ?? false;

            return Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: CheckboxListTile(
                value: isSelected,
                onChanged: (value) {
                  setState(() {
                    _selectedItems[item.orderItemId] = value ?? false;
                  });
                },
                activeColor: const Color(0xFFEE4D2D),
                controlAffinity: ListTileControlAffinity.leading,
                title: Row(
  children: [
    Text(
      'Số lượng:',
      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
    ),
    const SizedBox(width: 8),

    // 👉 CHỈ HIỂN THỊ NÚT +/- KHI quantity > 1
    if (item.quantity > 1)
      Row(
        children: [
          _qtyButton(
            icon: Icons.remove,
            onTap: () {
              setState(() {
                final current = _refundQuantities[item.orderItemId]!;
                if (current > 1) {
                  _refundQuantities[item.orderItemId] = current - 1;
                }
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              _refundQuantities[item.orderItemId].toString(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          _qtyButton(
            icon: Icons.add,
            onTap: () {
              setState(() {
                final current = _refundQuantities[item.orderItemId]!;
                if (current < item.quantity) {
                  _refundQuantities[item.orderItemId] = current + 1;
                }
              });
            },
          ),
        ],
      )
    else
      // 👉 quantity = 1 thì chỉ hiển thị số 1
      const Text(
        '1',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
  ],
),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildReasonSelection() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text(
                'Refund reason',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              SizedBox(width: 4),
              Text('*', style: TextStyle(color: Colors.red, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          ..._refundReasons.map((reason) {
            return RadioListTile<String>(
              value: reason,
              groupValue: _selectedReason,
              onChanged: (value) {
                setState(() {
                  _selectedReason = value;
                  if (value != _refundReasons.last) {
                    _reasonController.clear();
                  }
                });
              },
              activeColor: const Color(0xFFEE4D2D),
              title: Text(reason, style: const TextStyle(fontSize: 14)),
              contentPadding: EdgeInsets.zero,
              dense: true,
            );
          }).toList(),
          if (_selectedReason == _refundReasons.last) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Enter detailed reason...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFEE4D2D)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(4),
    child: Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, size: 16),
    ),
  );
}

  Widget _buildImageUpload() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text(
                'Evidence images',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              SizedBox(width: 4),
              Text('*', style: TextStyle(color: Colors.red, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Upload 1-5 images to prove the product issue',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._images.asMap().entries.map((entry) {
                final index = entry.key;
                final image = entry.value;

                return Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                        image: DecorationImage(
                          image: FileImage(image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
              if (_images.length < 5) ...[
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: const Icon(Icons.photo_library),
                              title: const Text('Select from library'),
                              onTap: () {
                                Navigator.pop(context);
                                _pickImages();
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.camera_alt),
                              title: const Text('Take a photo'),
                              onTap: () {
                                Navigator.pop(context);
                                _takePicture();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.shade300,
                        style: BorderStyle.solid,
                      ),
                      color: Colors.grey.shade50,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate,
                          size: 32,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_images.length}/5',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRefundSummary() {
    final refundAmount = _calculateRefundAmount();
    final selectedCount = _selectedItems.values
        .where((selected) => selected)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total refund amount',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Selected products ($selectedCount)',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              Text(
                '₫${refundAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEE4D2D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'The refund amount will be credited to your account within 5-7 business days',
                    style: TextStyle(fontSize: 11, color: Colors.blue.shade700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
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
        child: ElevatedButton(
          onPressed: _loading ? null : _submitRefund,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEE4D2D),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            disabledBackgroundColor: Colors.grey.shade300,
          ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'Submit a refund request',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }
}
