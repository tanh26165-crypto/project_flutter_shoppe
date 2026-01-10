import 'package:flutter/material.dart';
import 'package:project4/services/address_service.dart';

class AddEditAddressDialogWithRealAPI extends StatefulWidget {
  final Map<String, dynamic>? existingAddress;
  final Function(Map<String, dynamic>) onSave;

  const AddEditAddressDialogWithRealAPI({
    super.key,
    this.existingAddress,
    required this.onSave,
  });

  @override
  State<AddEditAddressDialogWithRealAPI> createState() => 
      _AddEditAddressDialogWithRealAPIState();
}

class _AddEditAddressDialogWithRealAPIState 
    extends State<AddEditAddressDialogWithRealAPI> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _addressService = AddressService(); // Sử dụng service
  
  String? _selectedProvinceId;
  String? _selectedProvinceName;
  String? _selectedDistrictId;
  String? _selectedDistrictName;
  String? _selectedWardCode;
  String? _selectedWardName;
  bool _isDefault = false;

  List<Map<String, dynamic>> _provinces = [];
  List<Map<String, dynamic>> _districts = [];
  List<Map<String, dynamic>> _wards = [];

  bool _loadingProvinces = false;
  bool _loadingDistricts = false;
  bool _loadingWards = false;

  @override
  void initState() {
    super.initState();
    _loadProvinces();
    
    if (widget.existingAddress != null) {
      final addr = widget.existingAddress!;
      _phoneController.text = addr['phone'] ?? '';
      _streetController.text = addr['street'] ?? '';
      _selectedProvinceId = addr['provinceId']?.toString();
      _selectedProvinceName = addr['provinceName'];
      _selectedDistrictId = addr['districtId']?.toString();
      _selectedDistrictName = addr['districtName'];
      _selectedWardCode = addr['wardCode'];
      _selectedWardName = addr['wardName'];
      _isDefault = addr['isDefault'] == true;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  // ✅ Load từ API thật
  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    
    try {
      final provinces = await _addressService.getProvinces();
      setState(() {
        _provinces = provinces;
        _loadingProvinces = false;
      });

      // If editing, load districts for pre-selected province
      if (widget.existingAddress != null && _selectedProvinceId != null) {
        await _loadDistricts(_selectedProvinceId!);
      }
    } catch (e) {
      print('Error: $e');
      setState(() => _loadingProvinces = false);
    }
  }

  // ✅ Load từ API thật
  Future<void> _loadDistricts(String provinceId) async {
    setState(() {
      _loadingDistricts = true;
      _districts = [];
      _wards = [];
      _selectedDistrictId = null;
      _selectedDistrictName = null;
      _selectedWardCode = null;
      _selectedWardName = null;
    });

    try {
      final districts = await _addressService.getDistricts(provinceId);
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });

      // If editing, load wards for pre-selected district
      if (widget.existingAddress != null && _selectedDistrictId != null) {
        await _loadWards(_selectedDistrictId!);
      }
    } catch (e) {
      print('Error: $e');
      setState(() => _loadingDistricts = false);
    }
  }

  // ✅ Load từ API thật
  Future<void> _loadWards(String districtId) async {
    setState(() {
      _loadingWards = true;
      _wards = [];
      _selectedWardCode = null;
      _selectedWardName = null;
    });

    try {
      final wards = await _addressService.getWards(districtId);
      setState(() {
        _wards = wards;
        _loadingWards = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => _loadingWards = false);
    }
  }

  void _saveAddress() {
    if (_formKey.currentState!.validate()) {
      if (_selectedProvinceId == null ||
          _selectedDistrictId == null ||
          _selectedWardCode == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the full address')),
        );
        return;
      }

      final addressData = {
        'id': widget.existingAddress?['id'],
        'phone': _phoneController.text.trim(),
        'street': _streetController.text.trim(),
        'provinceId': _selectedProvinceId,
        'provinceName': _selectedProvinceName,
        'districtId': _selectedDistrictId,
        'districtName': _selectedDistrictName,
        'wardCode': _selectedWardCode,
        'wardName': _selectedWardName,
        'isDefault': _isDefault
      };

      widget.onSave(addressData);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Same UI as before, chỉ thay đổi logic load data
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existingAddress == null ? 'Add new address' : 'Edit address',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _streetController,
                      decoration: const InputDecoration(
                        labelText: 'Street address',
                        hintText: 'E.g., 123 Nguyen Trai, Building A',
                        prefixIcon: Icon(Icons.home),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter street address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Province Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedProvinceId,
                      decoration: const InputDecoration(
                        labelText: 'Province/City',
                        border: OutlineInputBorder(),
                      ),
                      items: _loadingProvinces
                          ? []
                          : _provinces.map((p) {
                              return DropdownMenuItem(
                                value: p['ProvinceID'].toString(),
                                child: Text(p['ProvinceName']),
                              );
                            }).toList(),
                      onChanged: _loadingProvinces
                          ? null
                          : (value) {
                              setState(() {
                                _selectedProvinceId = value;
                                _selectedProvinceName = _provinces
                                    .firstWhere((p) => p['ProvinceID'].toString() == value)['ProvinceName'];
                              });
                              if (value != null) {
                                _loadDistricts(value);
                              }
                            },
                      validator: (value) => value == null ? 'Please select Province/City' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    // District Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedDistrictId,
                      decoration: const InputDecoration(
                        labelText: 'District',
                        border: OutlineInputBorder(),
                      ),
                      items: _loadingDistricts
                          ? []
                          : _districts.map((d) {
                              return DropdownMenuItem(
                                value: d['DistrictID'].toString(),
                                child: Text(d['DistrictName']),
                              );
                            }).toList(),
                      onChanged: _loadingDistricts || _districts.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                _selectedDistrictId = value;
                                _selectedDistrictName = _districts
                                    .firstWhere((d) => d['DistrictID'].toString() == value)['DistrictName'];
                              });
                              if (value != null) {
                                _loadWards(value);
                              }
                            },
                      validator: (value) => value == null ? 'Please select District' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    // Ward Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedWardCode,
                      decoration: const InputDecoration(
                        labelText: 'Ward/Village',
                        border: OutlineInputBorder(),
                      ),
                      items: _loadingWards
                          ? []
                          : _wards.map((w) {
                              return DropdownMenuItem<String>(
                                value: w['WardCode'],
                                child: Text(w['WardName']),
                              );
                            }).toList(),
                      onChanged: _loadingWards || _wards.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                _selectedWardCode = value;
                                _selectedWardName = _wards
                                    .firstWhere((w) => w['WardCode'] == value)['WardName'];
                              });
                            },
                      validator: (value) => value == null ? 'Please select Ward/Village' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    CheckboxListTile(
                      title: const Text('Set as default address'),
                      value: _isDefault,
                      activeColor: const Color(0xFFEE4D2D),
                      onChanged: (value) {
                        setState(() => _isDefault = value ?? false);
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveAddress,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEE4D2D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Save Address'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}