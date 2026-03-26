import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class WishlistService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Product>> getWishlist(String userId) {
    return _db.collection('Wishlist').doc(userId).collection('items').snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => Product.fromFirestore(doc.data(), doc.id)).toList());
  }

  Future<void> toggleWishlist(String userId, Product product) async {
    final docRef = _db.collection('Wishlist').doc(userId).collection('items').doc(product.id);
    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set(product.toMap());
    }
  }

  Future<bool> isFavorite(String userId, String productId) async {
    final doc = await _db.collection('Wishlist').doc(userId).collection('items').doc(productId).get();
    return doc.exists;
  }
}
