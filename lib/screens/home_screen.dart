import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/product_provider.dart';
import '../services/product_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

/// Màn hình chính của ứng dụng - Danh sách sản phẩm.
/// Hiển thị danh sách các mẫu Gundam, hỗ trợ tìm kiếm và lọc theo cấp độ (Grade).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  
  // Trạng thái lọc theo Grade (HG, MG, RG, PG, EG).
  String _selectedGrade = 'Tất cả';
  final List<String> _grades = ['Tất cả', 'HG', 'MG', 'RG', 'PG', 'EG'];
  
  // Hiệu ứng đường quét chạy dọc màn hình (giữ lại hiệu ứng nhưng đổi tên cho phổ thông).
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
    _searchController.dispose();
    _scanlineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final productService = ProductService();

    return Scaffold(
      backgroundColor: const Color(0xFF020202), 
      body: Stack(
        children: [
          // --- LỚP NỀN GRADIENT ---
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.5,
                  colors: [
                    Color(0xFF0A0A0F),
                    Color(0xFF020202),
                  ],
                ),
              ),
            ),
          ),

          // --- HIỆU ỨNG ĐƯỜNG QUÉT TRANG TRÍ ---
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
                        const Color(0xFFE21F26).withOpacity(0.1),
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
              // --- THANH TIÊU ĐỀ ---
              SliverAppBar(
                expandedHeight: 140,
                floating: true,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: const EdgeInsets.only(bottom: 20),
                  title: FadeInDown(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'GUNDAM',
                          style: TextStyle(
                            color: Color(0xFFE21F26),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 10,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'CỬA HÀNG MÔ HÌNH CHÍNH HÃNG',
                          style: TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                            fontSize: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 1,
                          width: 80,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Color(0xFFE21F26), Colors.transparent],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white24, size: 20),
                    onPressed: () {},
                  )
                ],
              ),

              // --- BỘ LỌC & TÌM KIẾM ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ô tìm kiếm
                      FadeInLeft(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D0D0D),
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Colors.white.withOpacity(0.05)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => productProvider.setSearchQuery(value),
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'Tìm kiếm mô hình...',
                              hintStyle: TextStyle(color: Colors.white24, letterSpacing: 1, fontSize: 12),
                              prefixIcon: Icon(Icons.search, color: Color(0xFFE21F26), size: 18),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        "PHÂN LOẠI MÔ HÌNH (GRADE)",
                        style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(height: 12),
                      // Danh sách Grade
                      SizedBox(
                        height: 35,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _grades.length,
                          itemBuilder: (context, index) {
                            final grade = _grades[index];
                            final isSelected = _selectedGrade == grade;
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedGrade = grade),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFE21F26).withOpacity(0.1) : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFFE21F26) : Colors.white10,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    grade.toUpperCase(),
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white38,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "DANH SÁCH SẢN PHẨM",
                            style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                          // Tổng số lượng
                          StreamBuilder<List<Product>>(
                            stream: productService.getProducts(),
                            builder: (context, snapshot) {
                              int count = 0;
                              if (snapshot.hasData) {
                                List<Product> list = snapshot.data!;
                                if (_selectedGrade != 'Tất cả') {
                                  list = list.where((p) => p.grade.toUpperCase() == _selectedGrade).toList();
                                }
                                count = productProvider.applyFilters(list).length;
                              }
                              return Text(
                                "$count sản phẩm",
                                style: const TextStyle(color: Color(0xFFE21F26), fontSize: 10, fontWeight: FontWeight.bold),
                              );
                            },
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 20),
                    ],
                  ),
                ),
              ),

              // --- LƯỚI SẢN PHẨM ---
              StreamBuilder<List<Product>>(
                stream: productService.getProducts(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Text(
                          'Lỗi kết nối: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => FadeIn(
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF111111),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          childCount: 6,
                        ),
                      ),
                    );
                  }

                  List<Product> products = snapshot.data ?? [];
                  if (_selectedGrade != 'Tất cả') {
                    products = products.where((p) => p.grade.toUpperCase() == _selectedGrade).toList();
                  }
                  final displayedProducts = productProvider.applyFilters(products);

                  if (displayedProducts.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ZoomIn(child: const Icon(Icons.search_off, color: Colors.white10, size: 60)),
                            const SizedBox(height: 10),
                            const Text(
                              'Không tìm thấy sản phẩm phù hợp',
                              style: TextStyle(color: Colors.white24, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return FadeInUp(
                            delay: Duration(milliseconds: 50 * index),
                            child: ProductCard(product: displayedProducts[index]),
                          );
                        },
                        childCount: displayedProducts.length,
                      ),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ],
      ),
    );
  }
}
