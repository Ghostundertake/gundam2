import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import 'checkout_screen.dart';

/// Màn hình Giỏ hàng của người dùng.
/// Cho phép xem danh sách sản phẩm đã chọn, điều chỉnh số lượng hoặc xóa sản phẩm.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items;

    return Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(
        title: FadeInDown(
          child: const Text('GIỎ HÀNG', 
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: cart.items.isEmpty
          ? Center(
              child: FadeIn(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.white10),
                    const SizedBox(height: 20),
                    const Text('Giỏ hàng của bạn đang trống.', 
                      style: TextStyle(color: Colors.white54, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE21F26),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('QUAY LẠI MUA SẮM', 
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    )
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: cartItems.length,
                    itemBuilder: (ctx, i) {
                      final item = cartItems[i];
                      return FadeInRight(
                        delay: Duration(milliseconds: 100 * i),
                        child: CartItemWidget(item: item, cart: cart),
                      );
                    },
                  ),
                ),
                // Phần tổng tiền và nút thanh toán
                FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, -5))
                      ],
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TỔNG THANH TOÁN', 
                                style: TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              Text(
                                _formatPrice(cart.totalAmount),
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFE21F26)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (ctx) => const CheckoutScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE21F26),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                elevation: 8,
                                shadowColor: const Color(0xFFE21F26).withOpacity(0.4),
                              ),
                              child: const Text('TIẾP TỤC THANH TOÁN', 
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white, letterSpacing: 1.5)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Widget hiển thị từng sản phẩm trong giỏ hàng.
class CartItemWidget extends StatelessWidget {
  final CartItem item;
  final CartProvider cart;

  const CartItemWidget({super.key, required this.item, required this.cart});

  /// Định dạng giá tiền.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.productId),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(15)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      onDismissed: (_) => cart.removeFromCart(item.productId),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[900], 
                  child: const Icon(Icons.broken_image, color: Colors.white10)
                ),
              ),
            ),
          ),
          title: Text(item.name, 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(_formatPrice(item.price), 
              style: const TextStyle(color: Color(0xFFE21F26), fontWeight: FontWeight.bold)),
          ),
          trailing: Container(
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.white70, size: 18),
                  onPressed: () => cart.updateQuantity(item.productId, item.quantity - 1),
                ),
                Text('${item.quantity}', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white70, size: 18),
                  onPressed: () => cart.updateQuantity(item.productId, item.quantity + 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
