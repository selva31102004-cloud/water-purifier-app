import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DealerService {
  static Future<void> register({
    required String name,
    required String businessName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    batch.set(db.collection('users').doc(user.uid), {
      'name': name,
      'email': email,
      'role': 'dealer',
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(db.collection('dealers').doc(user.uid), {
      'name': name,
      'businessName': businessName,
      'phone': phone,
      'email': email,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
    } on FirebaseException {
      await user.delete(); // half created account venaam
      rethrow;
    }
  }

  static Future<void> placeBulkOrder({
    required List<Map<String, dynamic>> items,
    required int total,
    required String address,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final db = FirebaseFirestore.instance;
    final dealer = (await db.collection('dealers').doc(uid).get()).data()!;

    await db.collection('orders').add({
      'userId': uid,
      'orderType': 'dealer',
      'name': dealer['businessName'],
      'phone': dealer['phone'],
      'address': address,
      'items': items,
      'total': total,
      'status': 'Placed',
      'paymentStatus': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
