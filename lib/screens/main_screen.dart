import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'profile_screen.dart';

/// Màn hình chính của ứng dụng.
/// Sử dụng thanh điều hướng phía dưới để chuyển đổi giữa các màn hình chính.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Chỉ số màn hình đang được chọn (mặc định là Trang chủ).
  int _selectedIndex = 0;

  // Danh sách các màn hình tương ứng với từng Tab.
  final List<Widget> _screens = [
    const HomeScreen(),
    const WishlistScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  /// Xử lý sự kiện khi người dùng nhấn vào các biểu tượng điều hướng.
  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      HapticFeedback.lightImpact(); // Rung nhẹ khi nhấn
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Hiệu ứng mờ dần khi chuyển đổi màn hình.
      body: FadeIn(
        key: ValueKey(_selectedIndex),
        duration: const Duration(milliseconds: 400),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF1A1A1A),
          selectedItemColor: const Color(0xFFE21F26), // Màu đỏ chủ đạo
          unselectedItemColor: Colors.white24,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: [
            _buildNavItem(Icons.home_outlined, Icons.home, 'TRANG CHỦ'),
            _buildNavItem(Icons.favorite_border, Icons.favorite, 'YÊU THÍCH'),
            _buildNavItem(Icons.shopping_cart_outlined, Icons.shopping_cart, 'GIỎ HÀNG'),
            _buildNavItem(Icons.person_outline, Icons.person, 'CÁ NHÂN'),
          ],
        ),
      ),
    );
  }

  /// Tạo mục điều hướng với hiệu ứng phóng to khi được chọn.
  BottomNavigationBarItem _buildNavItem(IconData icon, IconData activeIcon, String label) {
    return BottomNavigationBarItem(
      icon: Icon(icon),
      activeIcon: ZoomIn(child: Icon(activeIcon)),
      label: label,
    );
  }
}
