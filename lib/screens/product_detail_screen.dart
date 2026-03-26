import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';

/// Màn hình Chi tiết Sản phẩm.
/// Hiển thị thông tin chi tiết, hình ảnh và cho phép thêm vào giỏ hàng hoặc danh sách yêu thích.
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  late AnimationController _scanlineController;

  @override
  void initState() {
    super.initState();
    _scanlineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _scanlineController.dispose();
    super.dispose();
  }

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  /// Widget hiển thị hình ảnh sản phẩm.
  Widget _buildProductImage(String imageStr) {
    final trimmedStr = imageStr.trim();
    if (trimmedStr.isEmpty) return _buildErrorPlaceholder();

    return CachedNetworkImage(
      imageUrl: trimmedStr,
      width: double.infinity,
      fit: BoxFit.contain,
      placeholder: (context, url) => Container(
        color: const Color(0xFF020202),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFFE21F26), strokeWidth: 1)),
      ),
      errorWidget: (context, url, error) => _buildErrorPlaceholder(),
    );
  }

  /// Widget hiển thị khi không tải được ảnh.
  Widget _buildErrorPlaceholder() {
    return Container(
      color: const Color(0xFF0D0D0D),
      child: const Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.white10, size: 80),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final wishlist = Provider.of<WishlistProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: Stack(
        children: [
          // Lớp nền Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Color(0xFF0A0A0F),
                    Color(0xFF020202),
                  ],
                ),
              ),
            ),
          ),

          // Hiệu ứng đường quét trang trí mờ
          AnimatedBuilder(
            animation: _scanlineController,
            builder: (context, child) {
              return Positioned(
                top: _scanlineController.value * MediaQuery.of(context).size.height,
                left: 0,
                right: 0,
                height: 2,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFFE21F26).withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          CustomScrollView(
            slivers: [
              // Thanh tiêu đề và Hình ảnh sản phẩm
              SliverAppBar(
                expandedHeight: 480,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      PageView.builder(
                        itemCount: widget.product.images.isNotEmpty ? widget.product.images.length : 1,
                        onPageChanged: (i) => setState(() => _currentPage = i),
                        itemBuilder: (context, index) {
                          final img = widget.product.images.isNotEmpty ? widget.product.images[index] : widget.product.imageUrl;
                          return Hero(
                            tag: 'product-${widget.product.id}',
                            child: _buildProductImage(img),
                          );
                        },
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 180,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, const Color(0xFF020202)],
                            ),
                          ),
                        ),
                      ),
                      // Chỉ báo trang ảnh
                      if (widget.product.images.length > 1)
                        Positioned(
                          bottom: 40,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: widget.product.images.asMap().entries.map((entry) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: _currentPage == entry.key ? 20.0 : 8.0,
                                height: 2.0,
                                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                decoration: BoxDecoration(
                                  color: _currentPage == entry.key ? const Color(0xFFE21F26) : Colors.white24,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInLeft(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE21F26).withOpacity(0.1),
                                border: Border.all(color: const Color(0xFFE21F26).withOpacity(0.5)),
                              ),
                              child: Text(
                                widget.product.series.toUpperCase(),
                                style: const TextStyle(color: Color(0xFFE21F26), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                            Text(
                              "MÃ SẢN PHẨM: ${widget.product.id.substring(0, 8).toUpperCase()}",
                              style: const TextStyle(color: Colors.white24, fontSize: 9, letterSpacing: 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeInUp(
                        child: Text(
                          widget.product.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildMiniSpec(Icons.star_outline, "ĐÁNH GIÁ", widget.product.rating.toString()),
                          _buildMiniSpec(Icons.straighten, "TỈ LỆ", widget.product.scale),
                          _buildMiniSpec(Icons.category_outlined, "PHÂN LOẠI", widget.product.grade),
                        ],
                      ),
                      const SizedBox(height: 40),
                      
                      // Bảng thông số chi tiết
                      const Text("THÔNG TIN CHI TIẾT", style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D0D0D),
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
                        ),
                        child: Column(
                          children: [
                            _buildSpecRow("PHÂN LOẠI (GRADE)", widget.product.grade),
                            _buildSpecRow("DÒNG SẢN PHẨM", widget.product.category),
                            _buildSpecRow("GIÁ NIÊM YẾT", _formatPrice(widget.product.price)),
                            _buildSpecRow("THƯƠNG HIỆU / SERIES", widget.product.series),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      const Text("MÔ TẢ SẢN PHẨM", style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 15),
                      Text(
                        widget.product.description,
                        style: TextStyle(color: Colors.white.withOpacity(0.6), height: 1.8, fontSize: 14),
                      ),
                      const SizedBox(height: 160),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // Thanh công cụ mua hàng ở dưới cùng
      bottomSheet: Container(
        color: const Color(0xFF020202),
        padding: const EdgeInsets.fromLTRB(24, 15, 24, 40),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  cart.addToCart(widget.product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã thêm sản phẩm vào giỏ hàng'),
                      backgroundColor: Color(0xFFE21F26),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE21F26),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 5,
                ),
                child: const Text('MUA NGAY', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 14)),
              ),
            ),
            const SizedBox(width: 20),
            // Nút yêu thích
            GestureDetector(
              onTap: () => wishlist.toggleWishlist(widget.product),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  border: Border.all(color: Colors.white10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  wishlist.isFavorite(widget.product.id) ? Icons.favorite : Icons.favorite_border,
                  color: const Color(0xFFE21F26),
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget hiển thị thông số nhỏ.
  Widget _buildMiniSpec(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 30),
      child: Row(
        children: [
          Icon(icon, color: Colors.white24, size: 14),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white24, fontSize: 8, letterSpacing: 1)),
              Text(value.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget hiển thị hàng thông số trong bảng.
  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          Text(value.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
