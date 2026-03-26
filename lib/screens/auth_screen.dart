import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/auth_provider.dart';

/// Màn hình Đăng nhập / Đăng ký.
/// Xử lý xác thực người dùng qua Email, Google và Facebook.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  /// Hiển thị thông báo lỗi.
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Hiển thị thông báo thành công.
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Xử lý gửi biểu mẫu đăng nhập hoặc đăng ký.
  Future<void> _submit() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('Vui lòng điền đầy đủ thông tin');
      return;
    }

    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      bool success = false;
      if (_isLogin) {
        success = await auth.signIn(_emailController.text, _passwordController.text);
      } else {
        if (_nameController.text.isEmpty) {
          _showError('Vui lòng nhập tên của bạn');
          setState(() => _isLoading = false);
          return;
        }
        success = await auth.signUp(
          _emailController.text, 
          _passwordController.text, 
          _nameController.text
        );
      }

      if (success) {
        _showSuccess(_isLogin ? 'Chào mừng bạn trở lại!' : 'Đăng ký tài khoản thành công!');
      } else {
        _showError('Xác thực thất bại. Vui lòng kiểm tra lại thông tin.');
      }
    } catch (e) {
      _showError('Lỗi kết nối máy chủ.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Đăng nhập bằng tài khoản Google.
  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.signInWithGoogle();
      if (success) {
        _showSuccess('Đăng nhập Google thành công!');
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showError('Đăng nhập Google thất bại');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Đăng nhập bằng tài khoản Facebook.
  Future<void> _signInWithFacebook() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.signInWithFacebook();
      if (success) {
        _showSuccess('Đăng nhập Facebook thành công!');
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showError('Đăng nhập Facebook thất bại');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0A192F),
              const Color(0xFF121212),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Biểu tượng ứng dụng
                FadeInDown(
                  duration: const Duration(milliseconds: 800),
                  child: ZoomIn(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFD32F2F).withOpacity(0.1),
                        border: Border.all(color: const Color(0xFFD32F2F), width: 2),
                      ),
                      child: const Icon(Icons.shopping_bag_outlined, size: 60, color: Color(0xFFD32F2F)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FadeInUp(
                  duration: const Duration(milliseconds: 800),
                  child: Column(
                    children: [
                      const Text(
                        'GUNDAM SHOP',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                      const Text(
                        'CỬA HÀNG MÔ HÌNH CHÍNH HÃNG',
                        style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Column(
                    children: [
                      if (!_isLogin)
                        FadeInRight(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: _buildTextField(_nameController, 'HỌ VÀ TÊN', Icons.person),
                          ),
                        ),
                      
                      _buildTextField(_emailController, 'ĐỊA CHỈ EMAIL', Icons.email),
                      const SizedBox(height: 15),
                      _buildTextField(_passwordController, 'MẬT KHẨU', Icons.lock, obscure: true),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Color(0xFFD32F2F))
                    : ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 5,
                        ),
                        child: Text(
                          _isLogin ? 'ĐĂNG NHẬP' : 'ĐĂNG KÝ TÀI KHOẢN',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.5),
                        ),
                      ),
                ),
                
                const SizedBox(height: 15),
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(
                      _isLogin ? 'TẠO TÀI KHOẢN MỚI' : 'ĐÃ CÓ TÀI KHOẢN? ĐĂNG NHẬP',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                FadeInUp(
                  delay: const Duration(milliseconds: 700),
                  child: Row(
                    children: const [
                      Expanded(child: Divider(color: Colors.white10)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'HOẶC TIẾP TỤC VỚI',
                          style: TextStyle(color: Colors.white30, fontSize: 10, letterSpacing: 1),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.white10)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FadeInUp(
                  delay: const Duration(milliseconds: 800),
                  child: Row(
                    children: [
                      _buildSocialButton(
                        label: 'GOOGLE',
                        icon: Icons.g_mobiledata,
                        iconColor: Colors.red,
                        onTap: _signInWithGoogle,
                      ),
                      const SizedBox(width: 15),
                      _buildSocialButton(
                        label: 'FACEBOOK',
                        icon: Icons.facebook,
                        iconColor: Colors.blue,
                        onTap: _signInWithFacebook,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Nút đăng nhập mạng xã hội.
  Widget _buildSocialButton({required String label, required IconData icon, required Color iconColor, required VoidCallback onTap}) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: iconColor, size: 20),
        label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: const BorderSide(color: Colors.white10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          backgroundColor: const Color(0xFF1A1A1A),
        ),
      ),
    );
  }

  /// Ô nhập liệu văn bản.
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        prefixIcon: Icon(icon, color: const Color(0xFFD32F2F)),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: const Color(0xFF121212),
      ),
    );
  }
}
