import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

/// Lớp dịch vụ chính tương tác với Firebase Cloud Firestore.
/// Quản lý dữ liệu người dùng, Danh sách yêu thích (Wishlist) và Đơn hàng (Orders).
class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==========================================
  // --- PHẦN 1: QUẢN LÝ NGƯỜI DÙNG (USER) ---
  // ==========================================

  /// Lấy Stream dữ liệu người dùng để cập nhật giao diện thời gian thực (Real-time).
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream(String uid) {
    return _db.collection('Users').doc(uid).snapshots();
  }

  /// Lấy dữ liệu người dùng một lần (Single fetch).
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData(String uid) {
    return _db.collection('Users').doc(uid).get();
  }

  /// Cập nhật thông tin chi tiết của Phi công (Địa chỉ, Số điện thoại, Tên).
  Future<void> updateUserProfile(String uid, {String? address, String? phone, String? name}) async {
    final Map<String, dynamic> data = {};
    if (address != null) data['address'] = address;
    if (phone != null) data['phone'] = phone;
    if (name != null) data['name'] = name;
    
    await _db.collection('Users').doc(uid).set(data, SetOptions(merge: true));
  }

  // ===============================================
  // --- PHẦN 2: DANH SÁCH YÊU THÍCH (WISHLIST) ---
  // ===============================================

  /// Thêm một sản phẩm vào Kho lưu trữ cá nhân (Wishlist).
  /// Sử dụng cấu trúc Sub-collection để tối ưu hóa việc truy vấn theo từng User.
  Future<void> addToWishlist(Product product) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    await _db.collection('Wishlist')
        .doc(user.uid)
        .collection('items')
        .doc(product.id)
        .set(product.toMap());
  }

  /// Loại bỏ sản phẩm khỏi Kho lưu trữ cá nhân.
  Future<void> removeFromWishlist(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    await _db.collection('Wishlist')
        .doc(user.uid)
        .collection('items')
        .doc(productId)
        .delete();
  }

  /// Lấy Stream danh sách sản phẩm yêu thích của người dùng.
  Stream<List<Product>> getWishlistStream(String userId) {
    return _db.collection('Wishlist')
        .doc(userId)
        .collection('items')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map<Product>((doc) {
        return Product.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Đếm tổng số lượng sản phẩm trong Wishlist để hiển thị trên Dashboard.
  Stream<int> getWishlistCountStream(String userId) {
    return _db.collection('Wishlist')
        .doc(userId)
        .collection('items')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ==========================================
  // --- PHẦN 3: LỊCH SỬ NHIỆM VỤ (ORDERS) ---
  // ==========================================

  /// Đếm tổng số lượng đơn hàng đã thực hiện của Pilot.
  Stream<int> getOrderCountStream(String userId) {
    return _db.collection('Orders').where('userId', isEqualTo: userId).snapshots().map((snapshot) => snapshot.docs.length);
  }

  /// Truy vấn danh sách toàn bộ đơn hàng (Nhiệm vụ) của người dùng hiện tại.
  Stream<QuerySnapshot<Map<String, dynamic>>> getOrdersStream(String userId) {
    return _db.collection('Orders').where('userId', isEqualTo: userId).snapshots();
  }
}
