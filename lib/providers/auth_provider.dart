import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

/// Lớp quản lý trạng thái xác thực (Authentication Provider) sử dụng ChangeNotifier.
/// Đóng vai trò cầu nối giữa giao diện người dùng (UI) và dịch vụ xác thực (AuthService).
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;

  /// Lấy thông tin người dùng hiện tại từ Firebase.
  User? get user => _user;

  /// Kiểm tra xem người dùng đã đăng nhập hay chưa.
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    /// Lắng nghe sự thay đổi trạng thái đăng nhập từ Stream của Firebase.
    /// Tự động cập nhật biến [_user] và thông báo cho các Widget đang lắng nghe.
    _authService.userStream.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  /// Xử lý đăng nhập bằng Email và Mật khẩu. Trả về [true] nếu thành công.
  Future<bool> signIn(String email, String password) async {
    final result = await _authService.signIn(email, password);
    return result != null;
  }

  /// Xử lý đăng ký tài khoản mới. Trả về [true] nếu thành công.
  Future<bool> signUp(String email, String password, String name) async {
    final result = await _authService.signUp(email, password, name);
    return result != null;
  }

  /// Xử lý đăng nhập bằng tài khoản Google. Trả về [true] nếu thành công.
  Future<bool> signInWithGoogle() async {
    final result = await _authService.signInWithGoogle();
    return result != null;
  }

  /// Xử lý đăng nhập bằng tài khoản Facebook. Trả về [true] nếu thành công.
  Future<bool> signInWithFacebook() async {
    final result = await _authService.signInWithFacebook();
    return result != null;
  }

  /// Đăng xuất khỏi hệ thống và xóa thông tin phiên làm việc.
  Future<void> signOut() async {
    await _authService.signOut();
  }
}
