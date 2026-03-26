import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';

/// Màn hình Lịch sử đơn hàng.
/// Hiển thị danh sách các đơn hàng đã thực hiện, trạng thái và chi tiết từng đơn hàng.
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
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
        title: FadeInLeft(
          child: const Text('LỊCH SỬ ĐƠN HÀNG', 
            style: TextStyle(letterSpacing: 1.5, fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE21F26)))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: firebaseService.getOrdersStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFE21F26)));
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }

                // Hiển thị thông báo nếu chưa có đơn hàng nào.
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: FadeIn(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 80, color: Colors.white10),
                          const SizedBox(height: 20),
                          const Text('CHƯA CÓ ĐƠN HÀNG NÀO', 
                            style: TextStyle(color: Colors.white38, letterSpacing: 1, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          const Text('Hãy thực hiện đơn hàng đầu tiên của bạn ngay!', 
                            style: TextStyle(color: Colors.white24, fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                }

                // Sắp xếp đơn hàng mới nhất lên đầu.
                final orders = snapshot.data!.docs.toList();
                orders.sort((a, b) {
                  final aTime = a.data()['createdAt'] as Timestamp?;
                  final bTime = b.data()['createdAt'] as Timestamp?;
                  if (aTime == null || bTime == null) return 0;
                  return bTime.compareTo(aTime);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final orderDoc = orders[index];
                    final orderData = orderDoc.data();
                    final List items = orderData['items'] ?? [];
                    final subtotal = (orderData['subtotal'] ?? 0).toDouble();
                    final shippingFee = (orderData['shippingFee'] ?? 0).toDouble();
                    final totalAmount = (orderData['totalAmount'] ?? 0).toDouble();
                    final status = orderData['status'] ?? 'PENDING';
                    final Timestamp? createdAt = orderData['createdAt'] as Timestamp?;
                    
                    final dateStr = createdAt != null 
                        ? DateFormat('dd/MM/yyyy, HH:mm').format(createdAt.toDate()) 
                        : 'Đang xử lý...';

                    return FadeInUp(
                      delay: Duration(milliseconds: 100 * index),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            iconColor: const Color(0xFFE21F26),
                            collapsedIconColor: Colors.white24,
                            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('MÃ ĐƠN: #${orderDoc.id.substring(0, 6).toUpperCase()}', 
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                    _buildStatusBadge(status),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(dateStr, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text('TỔNG: ${_formatPrice(totalAmount)}', 
                                style: const TextStyle(color: Color(0xFFE21F26), fontWeight: FontWeight.bold, fontSize: 15)),
                            ),
                            children: [
                              const Divider(color: Colors.white10, height: 1),
                              // Danh sách sản phẩm trong đơn hàng
                              ...items.map((item) {
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.shopping_bag_outlined, color: Colors.white24, size: 18),
                                  title: Text(item['name'] ?? 'Sản phẩm', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                  trailing: Text('x${item['quantity']}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                                );
                              }).toList(),
                              const Divider(color: Colors.white10, height: 1),
                              // Tóm tắt chi phí và địa chỉ
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    _buildSummaryRow('Tạm tính', subtotal),
                                    _buildSummaryRow('Phí vận chuyển', shippingFee, isShipping: true),
                                    const Divider(color: Colors.white10, height: 20),
                                    _buildSummaryRow('TỔNG THANH TOÁN', totalAmount, isTotal: true),
                                    if (orderData['address'] != null) ...[
                                      const SizedBox(height: 15),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.local_shipping_outlined, color: Colors.white24, size: 16),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text('${orderData['address']} | ${orderData['phone'] ?? ''}', 
                                              style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                          ),
                                        ],
                                      ),
                                    ]
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  /// Hàng tóm tắt chi phí.
  Widget _buildSummaryRow(String label, double value, {bool isTotal = false, bool isShipping = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isTotal ? Colors.white : Colors.white38, fontSize: isTotal ? 14 : 12, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(_formatPrice(value), 
            style: TextStyle(color: isShipping ? Colors.orangeAccent : (isTotal ? const Color(0xFFE21F26) : Colors.white70), fontSize: isTotal ? 16 : 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// Nhãn hiển thị trạng thái đơn hàng.
  Widget _buildStatusBadge(String status) {
    Color color;
    String statusViet = 'ĐANG XỬ LÝ';
    switch (status.toUpperCase()) {
      case 'COMPLETED': color = Colors.green; statusViet = 'HOÀN THÀNH'; break;
      case 'PENDING': color = Colors.orange; statusViet = 'CHỜ XỬ LÝ'; break;
      case 'SHIPPED': color = Colors.blue; statusViet = 'ĐANG GIAO'; break;
      case 'CANCELLED': color = Colors.red; statusViet = 'ĐÃ HỦY'; break;
      default: color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        statusViet,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}
