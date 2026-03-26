import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

/// Màn hình Thanh toán bằng mã QR.
/// Hiển thị mã QR và thông tin tài khoản ngân hàng để người dùng chuyển khoản.
class PaymentQRScreen extends StatelessWidget {
  final double totalAmount;
  final VoidCallback onConfirm;

  const PaymentQRScreen({
    super.key,
    required this.totalAmount,
    required this.onConfirm,
  });

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('THANH TOÁN CHUYỂN KHOẢN', style: TextStyle(letterSpacing: 1.5)),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: const Text(
                  'QUÉT MÃ ĐỂ THANH TOÁN ĐƠN HÀNG',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFE21F26),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Hiển thị mã QR
              FadeIn(
                duration: const Duration(seconds: 1),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE21F26).withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: QrImageView(
                    data: "GUNDAM_SHOP_PAYMENT_${totalAmount.toStringAsFixed(0)}",
                    version: QrVersions.auto,
                    size: 250.0,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    Text(
                      'TỔNG TIỀN: ${_formatPrice(totalAmount)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'NGÂN HÀNG: GUNDAM SHOP VIỆT NAM\nSTK: 1234 5678 9012\nNỘI DUNG: THANH TOAN DON HANG',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, height: 1.5, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              // Nút xác nhận đã chuyển khoản
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE21F26),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'TÔI ĐÃ HOÀN TẤT CHUYỂN KHOẢN',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'HỦY GIAO DỊCH',
                  style: TextStyle(color: Colors.white38),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
