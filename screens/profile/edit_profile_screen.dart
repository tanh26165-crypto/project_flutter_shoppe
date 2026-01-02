import 'package:flutter/material.dart';
import 'package:project4/models/entities/user.dart';
import 'package:project4/services/account_service.dart';


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AccountService _accountService = AccountService();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  User? _user;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ================= LOAD PROFILE =================
  Future<void> _loadProfile() async {
    try {
      final data = await _accountService.getProfile();

      _user = data;
      _nameController.text = data.fullName;
      _emailController.text = data.email;
      _phoneController.text = data.phoneNumber ?? '';

      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError(e.toString());
    }
  }

  // ================= UPDATE PROFILE =================
  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showError('Tên không được để trống');
      return;
    }

    setState(() => _saving = true);

    try {
      await _accountService.updateProfile(
        _nameController.text.trim(),
        _phoneController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật thành công')),
      );

      Navigator.pop(context, true); // báo màn trước reload
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ================= PICK + UPLOAD AVATAR =================
  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return;

    setState(() => _uploadingAvatar = true);

    try {
      await _accountService.uploadAvatar(File(picked.path));

      // reload profile để lấy avatar mới
      await _loadProfile();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật avatar thành công')),
      );
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _uploadingAvatar = false);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Chỉnh Sửa Hồ Sơ'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _updateProfile,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Lưu',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          _buildAvatar(),
          const SizedBox(height: 24),
          _buildForm(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final avatarUrl = _user?.image; // backend trả full URL

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: Colors.grey.shade300,
            backgroundImage:
                avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? const Icon(Icons.person, size: 50, color: Colors.white)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFEE4D2D),
              child: _uploadingAvatar
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.camera_alt,
                          size: 16, color: Colors.white),
                      onPressed: _pickAvatar,
                      padding: EdgeInsets.zero,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildTextField('Tên', _nameController),
          _buildTextField(
            'Số điện thoại',
            _phoneController,
            keyboardType: TextInputType.phone,
          ),
          _buildTextField(
            'Email',
            _emailController,
            enabled: false, // email thường không cho sửa
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return ListTile(
      title: Text(label),
      trailing: SizedBox(
        width: 220,
        child: TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textAlign: TextAlign.end,
          decoration: const InputDecoration(
            border: InputBorder.none,
            hintText: 'Nhập...',
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}