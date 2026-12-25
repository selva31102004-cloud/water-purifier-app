import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';

class OrderService {
  static Future<void> placeOrder({
    required Map<Product, int> items,
    required int total,
    required String name,
    required String phone,
    required String address,
    required String paymentId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Login pannunga');

    await FirebaseFirestore.instance.collection('orders').add({
      'userId': user.uid,
      'name': name,
      'phone': phone,
      'address': address,
      'items': [
        for (final e in items.entries)
          {'name': e.key.name, 'price': e.key.price, 'quantity': e.value},
      ],
      'total': total,
      'status': 'Placed',
      'paymentStatus': 'Paid (Test)',
      'paymentId': paymentId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
