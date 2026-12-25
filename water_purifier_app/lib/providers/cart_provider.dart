import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final _service = CartService();
  final Map<Product, int> items = {};
  Future<void> _loading = Future.value();

  int get count => items.values.fold(0, (total, qty) => total + qty);

  int get total =>
      items.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  // Login aana udane saved cart ah eduthu varum
  Future<void> load() => _loading = _load();

  Future<void> _load() async {
    items.clear();
    try {
      final saved = await _service.loadCart();
      for (final entry in saved.entries) {
        final doc = await FirebaseFirestore.instance
            .collection('products')
            .doc(entry.key)
            .get();
        final data = doc.data();
        if (data == null) continue;
        final product = Product.fromMap(data);
        items[product] = (items[product] ?? 0) + entry.value;
      }
    } on FirebaseException catch (e) {
      debugPrint('Cart load error: ${e.message}');
    }
    notifyListeners();
  }

  void add(Product product) {
    items[product] = (items[product] ?? 0) + 1;
    _changed();
  }

  void decrease(Product product) {
    final qty = items[product] ?? 0;
    if (qty <= 1) {
      items.remove(product);
    } else {
      items[product] = qty - 1;
    }
    _changed();
  }

  void remove(Product product) {
    items.remove(product);
    _changed();
  }

  void clear() {
    items.clear();
    _changed();
  }

  Future<void> _changed() async {
    notifyListeners();
    try {
      await _loading;
      // Product document id = product name
      await _service.saveCart(
        {for (final e in items.entries) e.key.name: e.value},
      );
    } on FirebaseException catch (e) {
      debugPrint('Cart save error: ${e.message}');
    }
  }
}

final cart = CartProvider();
