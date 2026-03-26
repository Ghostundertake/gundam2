import 'package:flutter/material.dart';
import '../models/product.dart';

/// Lớp quản lý trạng thái Danh sách Sản phẩm (Product Provider).
/// Xử lý các logic phức tạp về Tìm kiếm, Lọc theo Grade/Series và Sắp xếp theo giá.
class ProductProvider with ChangeNotifier {
  // Các tiêu chí lọc và tìm kiếm hiện tại
  String _searchQuery = '';
  String _selectedGrade = 'Tất cả';
  String _selectedSeries = 'Tất cả';
  String _sortOrder = 'none'; // Các giá trị: 'asc' (tăng), 'desc' (giảm), 'none'

  // Getters để giao diện có thể truy cập trạng thái hiện tại
  String get selectedGrade => _selectedGrade;
  String get selectedSeries => _selectedSeries;
  String get sortOrder => _sortOrder;

  /// Trích xuất danh sách các Cấp độ (Grade) duy nhất từ dữ liệu sản phẩm để hiển thị bộ lọc.
  List<String> getGrades(List<Product> allProducts) {
    final Set<String> grades = allProducts
        .map((p) => p.grade.trim())
        .where((g) => g.isNotEmpty && g != 'None')
        .toSet();
    
    List<String> sortedGrades = grades.toList()..sort();
    return ['Tất cả', ...sortedGrades];
  }

  /// Trích xuất danh sách các Series duy nhất (Universal Century, SEED, etc.) từ dữ liệu.
  List<String> getSeries(List<Product> allProducts) {
    final Set<String> series = allProducts
        .map((p) => p.series.trim())
        .where((s) => s.isNotEmpty && s != 'Unknown')
        .toSet();
    
    List<String> sortedSeries = series.toList()..sort();
    return ['Tất cả', ...sortedSeries];
  }

  /// Hàm cốt lõi: Áp dụng tất cả các bộ lọc (Tìm kiếm, Grade, Series) và Sắp xếp vào danh sách gốc.
  List<Product> applyFilters(List<Product> allProducts) {
    List<Product> filtered = allProducts.where((product) {
      // 1. Kiểm tra từ khóa tìm kiếm
      final nameMatches = product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      
      // 2. Kiểm tra khớp Grade
      final gradeMatches = _selectedGrade == 'Tất cả' || 
          product.grade.trim().toLowerCase() == _selectedGrade.toLowerCase();
          
      // 3. Kiểm tra khớp Series
      final seriesMatches = _selectedSeries == 'Tất cả' || 
          product.series.trim().toLowerCase() == _selectedSeries.toLowerCase();
          
      return nameMatches && gradeMatches && seriesMatches;
    }).toList();

    // 4. Thực hiện sắp xếp theo giá nếu có yêu cầu
    if (_sortOrder == 'asc') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortOrder == 'desc') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    return filtered;
  }

  /// Cập nhật từ khóa tìm kiếm và thông báo cho giao diện làm mới.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Thiết lập bộ lọc theo Grade.
  void setGrade(String grade) {
    _selectedGrade = grade;
    notifyListeners();
  }

  /// Thiết lập bộ lọc theo Series.
  void setSeries(String series) {
    _selectedSeries = series;
    notifyListeners();
  }

  /// Thiết lập thứ tự sắp xếp giá.
  void setSortOrder(String order) {
    _sortOrder = order;
    notifyListeners();
  }
}
