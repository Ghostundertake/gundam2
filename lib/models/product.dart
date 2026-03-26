/// Lớp mô hình Sản phẩm (Product Model).
/// Đại diện cho một đơn vị Gundam trong hệ thống với đầy đủ thông số kỹ thuật.
class Product {
  final String id;          // Mã định danh duy nhất của sản phẩm
  final String name;        // Tên mẫu Gundam (ví dụ: RX-78-2)
  final double price;       // Giá niêm yết (VND)
  final String description; // Mô tả chi tiết kỹ thuật
  final String imageUrl;    // Ảnh đại diện chính
  final List<String> images; // Danh sách các ảnh chi tiết (Gallery)
  final String category;    // Loại đơn vị (Mobile Suit, Support Craft, etc.)
  final String grade;       // Cấp độ mô hình (HG, MG, RG, PG, EG)
  final String series;      // Series phim (Universal Century, SEED, etc.)
  final String scale;       // Tỷ lệ mô hình (1/144, 1/100, etc.)
  final double rating;      // Điểm đánh giá từ người dùng

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.images,
    required this.category,
    required this.grade,
    required this.series,
    required this.scale,
    required this.rating,
  });

  /// Chuyển đổi đối tượng Product sang Map để lưu trữ lên Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'image': imageUrl, 
      'images': images,
      'category': category,
      'grade': grade,
      'series': series,
      'scale': scale,
      'rating': rating,
    };
  }

  /// Khởi tạo đối tượng Product từ dữ liệu lấy về từ Firestore.
  /// Bao gồm bộ giải mã ảnh thông minh để xử lý nhiều định dạng dữ liệu khác nhau.
  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    List<String> imgs = [];

    // --- BỘ GIẢI MÃ ẢNH SIÊU CẤP ---
    // Xử lý các trường hợp ảnh là chuỗi đơn, danh sách, hoặc chuỗi JSON.
    void processValue(dynamic value) {
      if (value == null) return;
      
      if (value is List) {
        for (var item in value) {
          String s = item.toString().trim();
          if (s.isNotEmpty && s.startsWith('http') && !imgs.contains(s)) {
            imgs.add(s);
          }
        }
      } else if (value is String) {
        String s = value.trim();
        // Xử lý chuỗi dạng [url1, url2]
        if (s.startsWith('[') && s.endsWith(']')) {
          s = s.substring(1, s.length - 1);
        }
        
        List<String> parts = s.split(',');
        for (var part in parts) {
          String clean = part.trim()
              .replaceAll('"', '')
              .replaceAll("'", "")
              .replaceAll('[', '')
              .replaceAll(']', '');
          if (clean.isNotEmpty && clean.startsWith('http') && !imgs.contains(clean)) {
            imgs.add(clean);
          }
        }
      }
    }

    // Quét qua các tên trường ảnh phổ biến để đảm bảo không bỏ sót dữ liệu.
    final fields = ['image', 'imageUrl', 'img', 'image_url', 'url'];
    for (var f in fields) {
      processValue(data[f]);
    }

    String mainImg = imgs.isNotEmpty ? imgs[0] : '';

    return Product(
      id: id,
      name: data['name']?.toString() ?? data['title']?.toString() ?? 'Đơn vị Gundam',
      price: (data['price'] ?? 0).toDouble(),
      description: data['description']?.toString() ?? 'Chưa có thông số kỹ thuật chi tiết.',
      imageUrl: mainImg,
      images: imgs,
      category: data['category']?.toString() ?? 'Mobile Suit',
      grade: data['grade']?.toString() ?? 'HG',
      series: data['series']?.toString() ?? 'Universal Century',
      scale: data['scale']?.toString() ?? '1/144',
      rating: (data['rating'] ?? 5.0).toDouble(),
    );
  }
}
