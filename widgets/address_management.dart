import 'package:flutter/material.dart';
import 'package:project4/widgets/add_edit_addres_dialog.dart';

class AddressManagementWidget extends StatefulWidget {
  final List<Map<String, dynamic>> addresses;
  final Function(Map<String, dynamic>) onAddressSelected;
  final Function(Map<String, dynamic>) onAddressAdded;
  final Function(Map<String, dynamic>) onAddressUpdated;

  const AddressManagementWidget({
    super.key,
    required this.addresses,
    required this.onAddressSelected,
    required this.onAddressAdded,
    required this.onAddressUpdated,
  });

  @override
  State<AddressManagementWidget> createState() => _AddressManagementWidgetState();
}

class _AddressManagementWidgetState extends State<AddressManagementWidget> {
  void _showAddressSelection() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Địa chỉ của tôi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: [
                  ...widget.addresses.map((address) {
                    final street = address['street'] ?? '';
                    final wardName = address['wardName'] ?? '';
                    final districtName = address['districtName'] ?? '';
                    final provinceName = address['provinceName'] ?? '';
                    final phone = address['phone'] ?? '';
                    final isDefault = address['default'] == true || address['isDefault'] == true;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: InkWell(
                        onTap: () {
                          widget.onAddressSelected(address);
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(Icons.location_on, size: 18, color: Color(0xFFEE4D2D)),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            street,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isDefault)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEE4D2D),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'Mặc định',
                                        style: TextStyle(color: Colors.white, fontSize: 11),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$wardName, $districtName, $provinceName',
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                                  const SizedBox(width: 4),
                                  Text(
                                    phone,
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _showAddEditAddressDialog(address);
                                    },
                                    icon: const Icon(Icons.edit, size: 16),
                                    label: const Text('Sửa', style: TextStyle(fontSize: 13)),
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFFEE4D2D),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            SafeArea(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showAddEditAddressDialog(null);
                },
                icon: const Icon(Icons.add),
                label: const Text('Thêm địa chỉ mới'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEE4D2D),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditAddressDialog(Map<String, dynamic>? existingAddress) {
    final isEdit = existingAddress != null;
    
    showDialog(
      context: context,
      builder: (ctx) => AddEditAddressDialogWithRealAPI(
        existingAddress: existingAddress,
        onSave: (addressData) {
          if (isEdit) {
            widget.onAddressUpdated(addressData);
          } else {
            widget.onAddressAdded(addressData);
          }
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _showAddressSelection,
      child: const Text('Chọn địa chỉ'),
    );
  }
}
