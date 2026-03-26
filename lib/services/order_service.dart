import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> checkout({
    required String userId, 
    required List<CartItem> items, 
    required double subtotal,
    required double shippingFee,
    required double totalAmount,
    required String address,
    required String phone,
    required String paymentMethod,
    required String shippingMethod,
  }) async {
    final orderRef = _db.collection('Orders').doc();
    
    await orderRef.set({
      'orderId': orderRef.id,
      'userId': userId,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'totalAmount': totalAmount,
      'address': address,
      'phone': phone,
      'paymentMethod': paymentMethod,
      'shippingMethod': shippingMethod,
      'status': 'PENDING',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
