import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import 'wishlist_screen.dart';
import 'order_history_screen.dart';
import 'address_screen.dart';

/// Màn hình Thông tin cá nhân (Profile Screen).
/// Hiển thị thông tin người dùng, cấp bậc thành viên, điểm thưởng và các tùy chọn quản lý tài khoản.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Kích hoạt phản hồi rung khi tương tác.
  void _triggerHaptic() {
    HapticFeedback.mediumImpact();
  }

  /// Logic tính toán cấp bậc thành viên dựa trên số điểm tích lũy.
  Map<String, dynamic> _getRankInfo(int points) {
    if (points < 100) {
      return {'rank': 'THÀNH VIÊN MỚI', 'color': Colors.grey, 'progress': points / 100, 'next': 100};
    } else if (points < 500) {
      return {'rank': 'THÀNH VIÊN ĐỒNG', 'color': Colors.brown, 'progress': (points - 100) / 400, 'next': 500};
    } else if (points < 1000) {
      return {'rank': 'THÀNH VIÊN BẠC', 'color': Colors.blueGrey, 'progress': (points - 500) / 500, 'next': 1000};
    } else {
      return {'rank': 'THÀNH VIÊN VÀNG', 'color': Colors.amber, 'progress': 1.0, 'next': 9999};
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final firebaseService = FirebaseService();
    final user = auth.user;

    // Nếu chưa đăng nhập, hiển thị vòng xoay chờ.
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), 
      body: Stack(
        children: [
          // Lớp nền trang trí đơn giản.
          Opacity(
            opacity: 0.05,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://www.transparenttextures.com/patterns/carbon-fibre.png'),
                  repeat: ImageRepeat.repeat,
                ),
              ),
            ),
          ),
          // Lắng nghe dữ liệu thời gian thực từ Firestore.
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: firebaseService.getUserStream(user.uid),
            builder: (context, snapshot) {
              final userData = snapshot.data?.data();
              // Lấy thông tin người dùng.
              final username = userData?['name'] ?? user.displayName ?? 'Người dùng';
              final email = userData?['email'] ?? user.email ?? 'Chưa cập nhật email';
              final points = userData?['points'] ?? 0;
              final avatarUrl = userData?['avatarUrl'] ?? user.photoURL; 
              final rankInfo = _getRankInfo(points);

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    // --- PHẦN ĐẦU: AVATAR & CẤP BẬC ---
                    _buildUserHeader(username, email, avatarUrl, rankInfo),

                    const SizedBox(height: 20),
                    // --- THANH TIẾN TRÌNH THÀNH VIÊN ---
                    _buildExpBar(rankInfo, points),

                    // --- BẢNG THỐNG KÊ TÀI KHOẢN ---
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatCard(context, 'YÊU THÍCH', firebaseService.getWishlistCountStream(user.uid), Icons.favorite),
                          _buildStatCard(context, 'ĐƠN HÀNG', firebaseService.getOrderCountStream(user.uid), Icons.shopping_bag),
                          _buildStatCard(context, 'ĐIỂM THƯỞNG', Stream.value(points), Icons.stars, isValue: true),
                        ],
                      ),
                    ),

                    // --- NHÓM MENU QUẢN LÝ ---
                    _buildMenuSection('QUẢN LÝ ĐƠN HÀNG', [
                      _buildMenuTile(Icons.favorite_border, 'Danh sách yêu thích', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen()))),
                      _buildMenuTile(Icons.history, 'Lịch sử mua hàng', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()))),
                      _buildMenuTile(Icons.location_on_outlined, 'Địa chỉ giao hàng', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressScreen()))),
                    ]),

                    // --- NHÓM MENU TÀI KHOẢN ---
                    _buildMenuSection('CÀI ĐẶT TÀI KHOẢN', [
                      _buildMenuTile(Icons.person_outline, 'Chỉnh sửa hồ sơ', () => _showEditProfileDialog(context, user.uid, username)),
                      _buildMenuTile(Icons.notifications_none, 'Cài đặt thông báo', () {}),
                      _buildMenuTile(Icons.logout, 'Đăng xuất', () => _showLogoutDialog(context, auth), isLogout: true),
                    ]),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Widget hiển thị Avatar và tên người dùng.
  Widget _buildUserHeader(String name, String email, String? avatar, Map<String, dynamic> rank) {
    return FadeInDown(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: rank['color'].withOpacity(0.5), width: 2),
                ),
              ),
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[900],
                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                child: avatar == null ? Icon(Icons.person, size: 50, color: rank['color']) : null,
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: rank['color'],
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: rank['color'].withOpacity(0.3), blurRadius: 10)],
                  ),
                  child: Text(rank['rank'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(email, style: const TextStyle(color: Colors.white38, fontSize: 14)),
        ],
      ),
    );
  }

  /// Widget hiển thị tiến trình nâng cấp thành viên.
  Widget _buildExpBar(Map<String, dynamic> rank, int points) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TIẾN TRÌNH THÀNH VIÊN', style: TextStyle(color: rank['color'], fontSize: 10, fontWeight: FontWeight.bold)),
              Text('$points / ${rank['next']}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: rank['progress'],
              backgroundColor: Colors.white10,
              color: rank['color'],
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  /// Thẻ hiển thị số liệu thống kê.
  Widget _buildStatCard(BuildContext context, String label, Stream<int> stream, IconData icon, {bool isValue = false}) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        return Container(
          width: MediaQuery.of(context).size.width * 0.28,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFFE21F26), size: 20),
              const SizedBox(height: 10),
              Text('${snapshot.data ?? 0}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }

  /// Phân đoạn danh sách Menu.
  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 25, top: 25, bottom: 10),
          child: Text(title, style: const TextStyle(color: Color(0xFFE21F26), fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  /// Một hàng tùy chọn trong Menu.
  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap, {bool isLogout = false}) {
    return ListTile(
      onTap: () { _triggerHaptic(); onTap(); },
      leading: Icon(icon, color: isLogout ? Colors.redAccent : Colors.white70, size: 20),
      title: Text(title, style: TextStyle(color: isLogout ? Colors.redAccent : Colors.white, fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white10, size: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  /// Hộp thoại chỉnh sửa tên người dùng.
  void _showEditProfileDialog(BuildContext context, String uid, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Chỉnh sửa hồ sơ', style: TextStyle(color: Color(0xFFE21F26), fontSize: 18, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Họ và tên',
            labelStyle: TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('HỦY', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () async {
              await FirebaseService().updateUserProfile(uid, name: controller.text.trim());
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE21F26)),
            child: const Text('CẬP NHẬT'),
          ),
        ],
      ),
    );
  }

  /// Hộp thoại xác nhận đăng xuất.
  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Đăng xuất?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ở LẠI', style: TextStyle(color: Colors.white38))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.signOut();
            },
            child: const Text('ĐĂNG XUẤT', style: TextStyle(color: Color(0xFFE21F26))),
          ),
        ],
      ),
    );
  }
}
