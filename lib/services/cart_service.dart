import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<CartItem>> getCartItems(String userId) {
    return _db.collection('Carts').doc(userId).collection('items').snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => CartItem.fromMap(doc.data())).toList());
  }

  Future<void> addToCart(String userId, Product product) async {
    final cartRef = _db.collection('Carts').doc(userId).collection('items').doc(product.id);
    final doc = await cartRef.get();

    if (doc.exists) {
      await cartRef.update({'quantity': FieldValue.increment(1)});
    } else {
      await cartRef.set({
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'imageUrl': product.imageUrl,
        'quantity': 1,
      });
    }
  }

  Future<void> removeFromCart(String userId, String productId) async {
    await _db.collection('Carts').doc(userId).collection('items').doc(productId).delete();
  }

  Future<void> updateQuantity(String userId, String productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(userId, productId);
    } else {
      await _db.collection('Carts').doc(userId).collection('items').doc(productId).update({
        'quantity': quantity,
      });
    }
  }

  Future<void> clearCart(String userId) async {
    final items = await _db.collection('Carts').doc(userId).collection('items').get();
    for (var doc in items.docs) {
      await doc.reference.delete();
    }
  }
}
