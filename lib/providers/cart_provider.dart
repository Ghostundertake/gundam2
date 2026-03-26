import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';

/// Lớp quản lý trạng thái Giỏ hàng (Cart Provider).
/// Xử lý các thao tác thêm, xóa, cập nhật số lượng sản phẩm và tính toán tổng tiền.
class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();
  List<CartItem> _items = [];
  String? _userId;

  /// Danh sách các mặt hàng hiện có trong giỏ.
  List<CartItem> get items => _items;

  /// Tính toán tổng giá trị đơn hàng dựa trên đơn giá và số lượng từng món.
  double get totalAmount {
    return _items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  /// Cập nhật ID người dùng và thiết lập lắng nghe dữ liệu giỏ hàng từ Firestore.
  /// Khi [userId] thay đổi, hệ thống tự động tải lại danh sách mặt hàng tương ứng.
  void updateUserId(String? userId) {
    _userId = userId;
    if (userId != null) {
      _cartService.getCartItems(userId).listen((items) {
        _items = items;
        notifyListeners();
      });
    } else {
      _items = [];
      notifyListeners();
    }
  }

  /// Thêm một sản phẩm mới vào giỏ hàng của người dùng.
  Future<void> addToCart(Product product) async {
    if (_userId != null) {
      await _cartService.addToCart(_userId!, product);
    }
  }

  /// Loại bỏ một mặt hàng khỏi giỏ hàng theo mã sản phẩm (productId).
  Future<void> removeFromCart(String productId) async {
    if (_userId != null) {
      await _cartService.removeFromCart(_userId!, productId);
    }
  }

  /// Điều chỉnh số lượng (tăng/giảm) của một mặt hàng cụ thể.
  Future<void> updateQuantity(String productId, int quantity) async {
    if (_userId != null) {
      await _cartService.updateQuantity(_userId!, productId, quantity);
    }
  }

  /// Xóa sạch toàn bộ mặt hàng trong giỏ sau khi đặt hàng thành công hoặc người dùng yêu cầu.
  Future<void> clearCart() async {
    if (_userId != null) {
      await _cartService.clearCart(_userId!);
      _items = [];
      notifyListeners();
    }
  }
}
