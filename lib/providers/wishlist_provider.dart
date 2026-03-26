import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';

class WishlistProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  List<Product> _items = [];
  String? _userId;
  StreamSubscription? _wishlistSubscription;

  List<Product> get items => _items;

  void updateUserId(String? userId) {
    if (_userId == userId && _wishlistSubscription != null) return;
    
    _userId = userId;
    _wishlistSubscription?.cancel();
    _wishlistSubscription = null;
    
    if (userId != null && userId.isNotEmpty) {
      _wishlistSubscription = _firebaseService.getWishlistStream(userId).listen(
        (items) {
          _items = items;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Wishlist Stream Error: $error');
        },
      );
    } else {
      _items = [];
      notifyListeners();
    }
  }

  Future<void> toggleWishlist(Product product) async {
    if (_userId == null) return;
    
    final isFav = isFavorite(product.id);
    if (isFav) {
      await _firebaseService.removeFromWishlist(product.id);
    } else {
      await _firebaseService.addToWishlist(product);
    }
  }

  bool isFavorite(String productId) {
    return _items.any((p) => p.id == productId);
  }

  @override
  void dispose() {
    _wishlistSubscription?.cancel();
    super.dispose();
  }
}
