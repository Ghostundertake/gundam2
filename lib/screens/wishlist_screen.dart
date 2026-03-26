import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/product_card.dart';

/// Màn hình Danh sách yêu thích.
/// Hiển thị các sản phẩm mà người dùng đã đánh dấu yêu thích.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: FadeInDown(
          child: const Text('DANH SÁCH YÊU THÍCH', 
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<WishlistProvider>(
        builder: (ctx, wishlist, child) {
          // Hiển thị thông báo nếu danh sách trống.
          if (wishlist.items.isEmpty) {
            return Center(
              child: FadeIn(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Colors.white.withOpacity(0.1),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Danh sách yêu thích đang trống.',
                      style: TextStyle(color: Colors.white54, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Hãy khám phá thêm các mô hình mới để thêm vào đây!',
                      style: TextStyle(color: Colors.white30, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }

          // Hiển thị lưới các sản phẩm yêu thích.
          return GridView.builder(
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
            ),
            itemCount: wishlist.items.length,
            itemBuilder: (ctx, i) {
              return FadeInUp(
                delay: Duration(milliseconds: 100 * i),
                child: ProductCard(product: wishlist.items[i]),
              );
            },
          );
        },
      ),
    );
  }
}
