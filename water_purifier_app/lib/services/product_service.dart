import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import '../utils/sample_products.dart';

class ProductService {
  static final _db = FirebaseFirestore.instance;

  static Stream<List<Product>> watch() => _db.collection('products').snapshots().map(
        (s) => s.docs.map((d) => Product.fromMap(d.data())).toList(),
      );

  static Future<void> uploadSamples() async {
    final batch = _db.batch();
    for (final p in sampleProducts) {
      batch.set(_db.collection('products').doc(p.name), p.toMap());
    }
    await batch.commit();
  }
}