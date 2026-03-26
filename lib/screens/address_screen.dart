import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';

/// Màn hình Quản lý Địa chỉ giao hàng.
/// Cho phép người dùng cập nhật địa chỉ và số điện thoại liên lạc.
class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  bool _isFirstLoad = true;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Lưu thông tin địa chỉ và số điện thoại lên Firestore.
  void _saveAddress(String uid, FirebaseService service) async {
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();

    if (address.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ Địa chỉ và Số điện thoại.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      await service.updateUserProfile(uid, address: address, phone: phone);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CẬP NHẬT THÔNG TIN THÀNH CÔNG'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final firebaseService = FirebaseService();
    final user = auth.user;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        title: FadeInDown(
          child: const Text('ĐỊA CHỈ GIAO HÀNG', 
            style: TextStyle(letterSpacing: 1.2, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE21F26)))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: firebaseService.getUserStream(user.uid),
              builder: (context, snapshot) {
                // Tự động điền dữ liệu cũ vào các ô nhập liệu trong lần tải đầu tiên.
                if (snapshot.hasData && _isFirstLoad) {
                  final data = snapshot.data?.data();
                  _addressController.text = data?['address'] ?? '';
                  _phoneController.text = data?['phone'] ?? '';
                  _isFirstLoad = false;
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInUp(
                        duration: const Duration(milliseconds: 400),
                        child: _buildSectionTitle('ĐỊA CHỈ NHẬN HÀNG'),
                      ),
                      const SizedBox(height: 12),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: _buildTextField(_addressController, 'Số nhà, tên đường, phường/xã...', maxLines: 3),
                      ),
                      const SizedBox(height: 25),
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        child: _buildSectionTitle('SỐ ĐIỆN THOẠI LIÊN LẠC'),
                      ),
                      const SizedBox(height: 12),
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        child: _buildTextField(_phoneController, 'Nhập số điện thoại di động...', keyboardType: TextInputType.phone),
                      ),
                      const SizedBox(height: 40),
                      // Nút lưu thông tin
                      FadeInUp(
                        delay: const Duration(milliseconds: 800),
                        child: SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : () => _saveAddress(user.uid, firebaseService),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE21F26),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'CẬP NHẬT THÔNG TIN',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      FadeInUp(
                        delay: const Duration(milliseconds: 1000),
                        child: _buildInfoNote(),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  /// Tiêu đề phân đoạn.
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11),
    );
  }

  /// Ô nhập liệu tùy chỉnh.
  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE21F26)),
        ),
      ),
    );
  }

  /// Ghi chú hướng dẫn.
  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.02)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Color(0xFFE21F26), size: 18),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Địa chỉ này sẽ được sử dụng làm địa chỉ giao hàng mặc định cho các đơn hàng của bạn.',
              style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
