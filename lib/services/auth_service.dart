import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

/// Lớp dịch vụ xử lý các tác vụ xác thực (Authentication) của hệ thống.
/// Hỗ trợ: Đăng nhập Email, Google, Facebook và quản lý dữ liệu người dùng trên Firestore.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Stream theo dõi sự thay đổi trạng thái đăng nhập của người dùng.
  Stream<User?> get userStream => _auth.authStateChanges();

  /// Đăng ký tài khoản mới bằng Email và Mật khẩu.
  /// Sau khi tạo thành công, khởi tạo dữ liệu người dùng trên Firestore.
  Future<UserCredential?> signUp(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;

      if (user != null) {
        await _updateUserData(user, name: name);
      }
      return result;
    } catch (e) {
      print("Lỗi Đăng ký: ${e.toString()}");
      return null;
    }
  }

  /// Đăng nhập bằng Email và Mật khẩu đã có.
  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print("Lỗi Đăng nhập: ${e.toString()}");
      return null;
    }
  }

  /// Thực hiện đăng nhập thông qua tài khoản Google.
  /// Quy trình: Mở hộp thoại chọn tài khoản -> Lấy thông tin xác thực -> Đăng nhập vào Firebase -> Cập nhật Firestore.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      if (result.user != null) {
        // Đồng bộ thông tin từ Google sang hệ thống dữ liệu khách hàng
        await _updateUserData(result.user!, name: googleUser.displayName);
      }
      return result;
    } catch (e) {
      print("Lỗi Google Sign-In: ${e.toString()}");
      rethrow; // Chuyển tiếp lỗi để Provider hiển thị thông báo cho người dùng
    }
  }

  /// Thực hiện đăng nhập thông qua tài khoản Facebook.
  /// Quy trình: Yêu cầu quyền truy cập -> Lấy mã thông báo -> Đăng nhập vào Firebase -> Lấy thông tin hồ sơ.
  Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult loginResult = await FacebookAuth.instance.login();
      if (loginResult.status == LoginStatus.success) {
        final AuthCredential credential = FacebookAuthProvider.credential(loginResult.accessToken!.tokenString);
        UserCredential result = await _auth.signInWithCredential(credential);
        
        if (result.user != null) {
          final userData = await FacebookAuth.instance.getUserData();
          await _updateUserData(result.user!, name: userData['name']);
        }
        return result;
      }
      return null;
    } catch (e) {
      print("Lỗi Facebook Sign-In: ${e.toString()}");
      rethrow;
    }
  }

  /// Cập nhật hoặc Khởi tạo hồ sơ người dùng trong bộ sưu tập 'Users' trên Firestore.
  /// Đảm bảo thông tin như Tên, Email, Avatar và thời gian đăng nhập được lưu trữ đồng bộ.
  Future<void> _updateUserData(User user, {String? name}) async {
    await _db.collection('Users').doc(user.uid).set({
      'uid': user.uid,
      'name': name ?? user.displayName ?? 'Khách hàng',
      'email': user.email,
      'avatarUrl': user.photoURL, // Đồng bộ hóa ảnh đại diện từ mạng xã hội
      'lastLogin': FieldValue.serverTimestamp(), // Ghi nhận thời gian hoạt động cuối cùng
    }, SetOptions(merge: true));
  }

  /// Đăng xuất khỏi toàn bộ các dịch vụ (Firebase, Google, Facebook).
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await FacebookAuth.instance.logOut();
    await _auth.signOut();
  }
}
