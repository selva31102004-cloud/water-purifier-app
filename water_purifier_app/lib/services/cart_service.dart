import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  DocumentReference<Map<String, dynamic>> get _doc {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Login pannunga');
    return FirebaseFirestore.instance.collection('carts').doc(user.uid);
  }

  // items: {productId: quantity}
  Future<void> saveCart(Map<String, int> items) {
    return _doc.set({
      'items': items,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, int>> loadCart() async {
    final snap = await _doc.get();
    final items = snap.data()?['items'] as Map<String, dynamic>? ?? {};
    return items.map((id, qty) => MapEntry(id, (qty as num).toInt()));
  }
}