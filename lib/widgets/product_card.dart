import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../providers/wishlist_provider.dart';
import 'shimmer_loading.dart';

/// Thẻ hiển thị sản phẩm thu nhỏ.
/// Hiển thị hình ảnh, tên, giá và phân loại của sản phẩm.
class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  /// Định dạng giá tiền sang VND.
  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(price);
  }

  /// Trả về màu sắc tương ứng với từng cấp độ sản phẩm (Grade).
  Color _getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'HG': return Colors.blue.shade700;
      case 'MG': return const Color(0xFFE21F26);
      case 'RG': return Colors.amber.shade700;
      case 'PG': return Colors.deepPurple;
      case 'EG': return Colors.green.shade600;
      default: return Colors.grey.shade800;
    }
  }

  /// Widget hiển thị hình ảnh sản phẩm với hiệu ứng tải.
  Widget _buildImage(String imageStr) {
    final trimmedStr = imageStr.trim();
    
    if (trimmedStr.isEmpty) {
      return _buildErrorPlaceholder('KHÔNG CÓ ẢNH');
    }

    return Image.network(
      trimmedStr,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const ShimmerLoading.rectangular(height: 200);
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorPlaceholder('LỖI TẢI ẢNH');
      },
    );
  }

  /// Widget hiển thị khi ảnh gặp lỗi.
  Widget _buildErrorPlaceholder(String label) {
    return Container(
      color: const Color(0xFF1A1A1A), 
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.broken_image, color: Color(0xFFE21F26), size: 30),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white24, fontSize: 8)),
          ],
        )
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    final isFav = wishlist.isFavorite(product.id);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => ProductDetailScreen(product: product))),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: const Color(0xFF1A1A1A),
        elevation: 4,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hình ảnh sản phẩm với hiệu ứng Hero chuyển cảnh
                Expanded(
                  child: Hero(tag: 'product-${product.id}', child: _buildImage(product.imageUrl)),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Nhãn Phân loại (Grade)
                          if (product.grade != 'None' && product.grade.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(color: _getGradeColor(product.grade), borderRadius: BorderRadius.circular(3)),
                              child: Text(product.grade, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                          const SizedBox(width: 4),
                          // Tên Series/Thương hiệu
                          Expanded(
                            child: Text(
                              product.series,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9, color: Colors.white38, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Tên sản phẩm
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      // Giá tiền và Tỉ lệ
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatPrice(product.price), style: const TextStyle(color: Color(0xFFE21F26), fontWeight: FontWeight.bold, fontSize: 13)),
                          if (product.scale != 'N/A' && product.scale.isNotEmpty)
                            Text(product.scale, style: const TextStyle(fontSize: 9, color: Colors.white54)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Nút yêu thích (Trái tim)
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                onTap: () => wishlist.toggleWishlist(product),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? const Color(0xFFE21F26) : Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
