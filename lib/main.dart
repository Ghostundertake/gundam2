import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/wishlist_provider.dart';
import 'services/notification_service.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';

/// Điểm khởi đầu của ứng dụng (Entry Point).
/// Thực hiện khởi tạo Firebase, các dịch vụ nền và quản lý trạng thái toàn cục.
void main() async {
  // Đảm bảo Flutter framework đã sẵn sàng trước khi gọi các hàm async
  WidgetsFlutterBinding.ensureInitialized();
  
  // Khởi tạo kết nối với Firebase Console
  await Firebase.initializeApp();
  
  // Cấu hình Firestore: Cho phép truy cập dữ liệu khi không có mạng (Offline Persistence)
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  
  // Khởi tạo hệ thống thông báo đẩy (Firebase Cloud Messaging)
  await NotificationService().init();

  runApp(const GundamApp());
}

/// Widget gốc của ứng dụng Gundam Shop.
/// Thiết lập các Provider để quản lý dữ liệu xuyên suốt các màn hình và định hình Theme hệ thống.
class GundamApp extends StatelessWidget {
  const GundamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Quản lý đăng nhập/đăng ký
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // Quản lý danh sách sản phẩm và bộ lọc
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        
        // Quản lý Giỏ hàng (Phụ thuộc vào ID người dùng từ AuthProvider)
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) => cart!..updateUserId(auth.user?.uid),
        ),
        
        // Quản lý Danh sách yêu thích (Phụ thuộc vào ID người dùng từ AuthProvider)
        ChangeNotifierProxyProvider<AuthProvider, WishlistProvider>(
          create: (_) => WishlistProvider(),
          update: (_, auth, wishlist) => wishlist!..updateUserId(auth.user?.uid),
        ),
      ],
      child: MaterialApp(
        title: 'Gundam Shop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFFE21F26), // Màu đỏ đặc trưng
          scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Nền tối hiện đại
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFE21F26),
            secondary: Color(0xFF007BFF), 
            surface: Color(0xFF121212),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        // Điều hướng thông minh: Nếu đã đăng nhập thì vào trang chính, ngược lại hiện màn hình đăng nhập
        home: Consumer<AuthProvider>(
          builder: (ctx, auth, _) => auth.isAuthenticated ? const MainScreen() : const AuthScreen(),
        ),
      ),
    );
  }
}
