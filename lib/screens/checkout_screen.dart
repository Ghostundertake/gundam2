import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../services/order_service.dart';
import '../services/firebase_service.dart';
import 'payment_qr_screen.dart';

/// Màn hình Thanh toán (Checkout Screen).
/// Cho phép người dùng nhập địa chỉ, chọn phương thức vận chuyển và thanh toán.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _voucherController = TextEditingController();
  final _firebaseService = FirebaseService();
  
  bool _isProcessing = false;
  bool _isLoadingProfile = true;

  String _selectedShipping = 'STANDARD';
  String _selectedPayment = 'COD';
  
  double _discountAmount = 0.0;
  String? _appliedVoucher;

  // Phí vận chuyển cố định.
  final Map<String, double> _shippingFees = {
    'STANDARD': 30000.0,
    'EXPRESS': 50000.0,
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  /// Tải thông tin người dùng (địa chỉ, số điện thoại) từ Firestore.
  Future<void> _loadUserProfile() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user != null) {
      try {
        final doc = await _firebaseService.getUserData(auth.user!.uid);
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          setState(() {
            _addressController.text = data['address'] ?? '';
            _phoneController.text = data['phone'] ?? '';
          });
        }
      } catch (e) {
        debugPrint('Lỗi khi tải hồ sơ: $e');
      }
    }
    setState(() => _isLoadingProfile = false);
  }

  /// Tính toán tổng số tiền cần thanh toán.
  double _calculateTotal(double subtotal) {
    if (subtotal <= 0) return 0.0;
    final shippingFee = _shippingFees[_selectedShipping]!;
    return subtotal + shippingFee - _discountAmount;
  }

  /// Áp dụng mã giảm giá.
  void _applyVoucher() {
    final code = _voucherController.text.trim().toUpperCase();
    if (code == 'GUNDAM10') {
      setState(() {
        _discountAmount = 50000.0;
        _appliedVoucher = code;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã áp dụng mã: Giảm ${_formatPrice(50000)}!'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mã giảm giá không hợp lệ'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _voucherController.dispose();
    super.dispose();
  }

  /// Xử lý đặt hàng.
  Future<void> _processOrder() async {
    if (_addressController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập địa chỉ và số điện thoại giao hàng')),
      );
      return;
    }

    if (_selectedPayment == 'BANK') {
      _navigateToQR();
      return;
    }

    _completeOrder();
  }

  /// Chuyển sang màn hình quét mã QR thanh toán.
  void _navigateToQR() {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final total = _calculateTotal(cart.totalAmount);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentQRScreen(
          totalAmount: total,
          onConfirm: _completeOrder,
        ),
      ),
    );
  }

  /// Hoàn tất quy trình đặt hàng và lưu lên Firestore.
  Future<void> _completeOrder() async {
    if (!mounted) return;
    setState(() => _isProcessing = true);

    try {
      final cart = Provider.of<CartProvider>(context, listen: false);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final orderService = OrderService();

      final subtotal = cart.totalAmount;
      final shippingFee = _shippingFees[_selectedShipping]!;
      final total = _calculateTotal(subtotal);

      // 1. Gửi đơn hàng lên Firestore.
      await orderService.checkout(
        userId: auth.user!.uid,
        items: cart.items,
        subtotal: subtotal,
        shippingFee: shippingFee,
        totalAmount: total,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        paymentMethod: _selectedPayment,
        shippingMethod: _selectedShipping,
      );

      // 2. Cập nhật thông tin địa chỉ mới nhất vào hồ sơ người dùng.
      await _firebaseService.updateUserProfile(
        auth.user!.uid,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      // 3. Xóa giỏ hàng sau khi đặt hàng thành công.
      await cart.clearCart();
      
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _discountAmount = 0.0;
          _appliedVoucher = null;
          _voucherController.clear();
        });
        
        // 4. Hiển thị thông báo thành công.
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đặt hàng thất bại: $e')));
      }
    }
  }

  /// Hiển thị hộp thoại đặt hàng thành công.
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15), 
          side: const BorderSide(color: Color(0xFFE21F26), width: 1)
        ),
        content: ElasticIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 60),
              const SizedBox(height: 20),
              const Text('ĐẶT HÀNG THÀNH CÔNG', 
                style: TextStyle(color: Color(0xFFE21F26), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 10),
              const Text('Đơn hàng của bạn đang được chuẩn bị và sẽ sớm được giao đến!', 
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('VỀ TRANG CHỦ', style: TextStyle(color: Color(0xFFE21F26))),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final subtotal = cart.totalAmount;
    
    // Logic hiển thị phí vận chuyển và tổng tiền khi giỏ hàng trống (sau khi thanh toán).
    final displayShippingFee = subtotal > 0 ? _shippingFees[_selectedShipping]! : 0.0;
    final displayTotal = subtotal > 0 ? _calculateTotal(subtotal) : 0.0;
    final displayDiscount = subtotal > 0 ? _discountAmount : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: FadeInLeft(child: const Text('THANH TOÁN', style: TextStyle(letterSpacing: 1.2))),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
      ),
      body: _isLoadingProfile 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFE21F26)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('ĐỊA CHỈ NHẬN HÀNG'),
                const SizedBox(height: 15),
                _buildTextField(_addressController, Icons.location_on_outlined, 'Địa chỉ giao hàng'),
                const SizedBox(height: 12),
                _buildTextField(_phoneController, Icons.phone_android_outlined, 'Số điện thoại liên lạc', keyboardType: TextInputType.phone),
                
                const SizedBox(height: 30),
                _buildSectionTitle('MÃ GIẢM GIÁ'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildTextField(_voucherController, Icons.confirmation_number_outlined, 'Nhập mã giảm giá')),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: subtotal > 0 ? _applyVoucher : null,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE21F26), padding: const EdgeInsets.symmetric(vertical: 15)),
                      child: const Text('ÁP DỤNG'),
                    )
                  ],
                ),

                const SizedBox(height: 30),
                _buildSectionTitle('PHƯƠNG THỨC VẬN CHUYỂN'),
                const SizedBox(height: 12),
                _buildShippingOption('STANDARD', 'Giao hàng Tiêu chuẩn', '3-5 Ngày', 30000.0),
                _buildShippingOption('EXPRESS', 'Giao hàng Hỏa tốc', '1-2 Ngày', 50000.0),

                const SizedBox(height: 30),
                _buildSectionTitle('PHƯƠNG THỨC THANH TOÁN'),
                const SizedBox(height: 12),
                _buildPaymentOption('COD', 'Thanh toán khi nhận hàng (COD)', Icons.payments_outlined),
                _buildPaymentOption('BANK', 'Chuyển khoản ngân hàng (Quét mã QR)', Icons.qr_code_scanner),

                const SizedBox(height: 30),
                _buildSectionTitle('TÓM TẮT ĐƠN HÀNG'),
                const SizedBox(height: 12),
                _buildCostRow('Tạm tính', subtotal),
                _buildCostRow('Phí vận chuyển', displayShippingFee, isShipping: true),
                if (displayDiscount > 0) _buildCostRow('Giảm giá', -displayDiscount, isDiscount: true),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(color: Colors.white10)),
                _buildCostRow('TỔNG THANH TOÁN', displayTotal, isTotal: true),

                const SizedBox(height: 40),
                FadeInUp(
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: (_isProcessing || subtotal <= 0) ? null : _processOrder,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE21F26), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: _isProcessing 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('XÁC NHẬN ĐẶT HÀNG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
    );
  }

  /// Tiêu đề mỗi phân đoạn.
  Widget _buildSectionTitle(String title) {
    return FadeInUp(child: Text(title, style: const TextStyle(color: Color(0xFFE21F26), fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 13)));
  }

  /// Lựa chọn phương thức vận chuyển.
  Widget _buildShippingOption(String value, String title, String subtitle, double price) {
    bool isSelected = _selectedShipping == value;
    final cart = Provider.of<CartProvider>(context, listen: false);
    final subtotal = cart.totalAmount;

    return GestureDetector(
      onTap: subtotal > 0 ? () => setState(() => _selectedShipping = value) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE21F26).withOpacity(0.1) : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFFE21F26) : Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? const Color(0xFFE21F26) : Colors.white24),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            Text(_formatPrice(subtotal > 0 ? price : 0.0), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  /// Lựa chọn phương thức thanh toán.
  Widget _buildPaymentOption(String value, String title, IconData icon) {
    bool isSelected = _selectedPayment == value;
    final cart = Provider.of<CartProvider>(context, listen: false);
    final subtotal = cart.totalAmount;

    return GestureDetector(
      onTap: subtotal > 0 ? () => setState(() => _selectedPayment = value) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE21F26).withOpacity(0.1) : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFFE21F26) : Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFFE21F26) : Colors.white24),
            const SizedBox(width: 15),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFFE21F26), size: 20),
          ],
        ),
      ),
    );
  }

  /// Ô nhập văn bản tùy chỉnh.
  Widget _buildTextField(TextEditingController controller, IconData icon, String label, {TextInputType keyboardType = TextInputType.text}) {
    return FadeInUp(
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFFE21F26), size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE21F26))),
        ),
      ),
    );
  }

  /// Hàng hiển thị chi phí.
  Widget _buildCostRow(String label, double amount, {bool isTotal = false, bool isShipping = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isTotal ? Colors.white : Colors.white60, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 16 : 14)),
          Text(
            '${amount < 0 ? "-" : ""}${_formatPrice(amount.abs())}',
            style: TextStyle(
              color: isTotal ? const Color(0xFFE21F26) : (isShipping ? Colors.orangeAccent : (isDiscount ? Colors.green : Colors.white)),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14
            )
          ),
        ],
      ),
    );
  }
}
