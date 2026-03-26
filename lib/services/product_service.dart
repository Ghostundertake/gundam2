import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Returning to 'Product' (singular) as used in your previous working versions
  Stream<List<Product>> getProducts() {
    return _db.collection('Product').snapshots().map((snapshot) {
      print('DEBUG: Found ${snapshot.docs.length} products in "Product" collection');
      return snapshot.docs.map((doc) {
        try {
          final data = doc.data();
          // Log specific image info for the first few items to verify
          if (data.containsKey('image')) {
            print('DEBUG: Product ${doc.id} has "image" field: ${data['image']}');
          } else {
            print('DEBUG: Product ${doc.id} MISSING "image" field. Available fields: ${data.keys.toList()}');
          }
          return Product.fromFirestore(data, doc.id);
        } catch (e) {
          print('Error parsing product ${doc.id}: $e');
          return Product(
            id: doc.id,
            name: 'Data Error',
            price: 0,
            description: '',
            imageUrl: '',
            images: [],
            category: '',
            grade: '',
            series: '',
            scale: '',
            rating: 0,
          );
        }
      }).toList();
    });
  }

  Future<List<Product>> searchProducts(String query) async {
    QuerySnapshot snapshot = await _db.collection('Product').get();
    return snapshot.docs
        .map((doc) => Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .where((product) => product.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
