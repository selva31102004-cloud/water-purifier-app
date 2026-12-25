import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/dealer_service.dart';
import '../services/product_service.dart';
import '../widgets/product_image.dart';

const _step = 5; // minimum bulk quantity
int wholesalePrice(Product p) => (p.price * 0.8).round(); // 20% discount

class DealerHomeScreen extends StatefulWidget {
  const DealerHomeScreen({super.key});

  @override
  State<DealerHomeScreen> createState() => _DealerHomeScreenState();
}

class _DealerHomeScreenState extends State<DealerHomeScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  late final _products = ProductService.watch();
  late final _orders = FirebaseFirestore.instance
      .collection('orders')
      .where('userId', isEqualTo: _uid)
      .snapshots();
  late final _profile =
      FirebaseFirestore.instance.collection('dealers').doc(_uid).snapshots();

  final Map<Product, int> _selected = {};
  int _tab = 0;
  bool _loading = false;

  int get _total => _selected.entries
      .fold(0, (value, e) => value + wholesalePrice(e.key) * e.value);

  void _change(Product p, int by) {
    setState(() {
      final qty = (_selected[p] ?? 0) + by;
      if (qty <= 0) {
        _selected.remove(p);
      } else {
        _selected[p] = qty;
      }
    });
  }

  Future<void> _order() async {
    final messenger = ScaffoldMessenger.of(context);
    var text = '';
    final address = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delivery address'),
        content: TextField(maxLines: 3, onChanged: (v) => text = v),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, text.trim()),
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
    if (address == null) return;
    if (address.length < 10) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Enter full address')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await DealerService.placeBulkOrder(
        items: [
          for (final e in _selected.entries)
            {
              'name': e.key.name,
              'price': wholesalePrice(e.key),
              'quantity': e.value,
            },
        ],
        total: _total,
        address: address,
      );
      _selected.clear();
      messenger.showSnackBar(
        const SnackBar(content: Text('Bulk order placed')),
      );
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message ?? 'Order failed')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dealer Store'),
        actions: const [
          IconButton(icon: Icon(Icons.logout), onPressed: AuthService.logout),
        ],
      ),
      body: [_productTab, _orderTab, _profileTab][_tab](),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store), label: 'Products'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _productTab() {
    return StreamBuilder<List<Product>>(
      stream: _products,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final products = snapshot.data;
        if (products == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, i) {
                  final p = products[i];
                  return ListTile(
                    leading: SizedBox(
                      width: 56,
                      child: ProductImage(url: p.imageUrl),
                    ),
                    title: Text(p.name),
                    subtitle: Text(
                        'Wholesale ₹${wholesalePrice(p)}  (MRP ₹${p.price})'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => _change(p, -_step),
                        ),
                        Text('${_selected[p] ?? 0}'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _change(p, _step),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_selected.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: _loading
                    ? const CircularProgressIndicator()
                    : FilledButton(
                        onPressed: _order,
                        child: Text('Bulk Order  ₹$_total'),
                      ),
              ),
          ],
        );
      },
    );
  }

  Widget _orderTab() {
    return StreamBuilder(
      stream: _orders,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snapshot.data!.docs.map((d) => d.data()).toList();
        final now = Timestamp.now();
        orders.sort((a, b) => ((b['createdAt'] ?? now) as Timestamp)
            .compareTo((a['createdAt'] ?? now) as Timestamp));
        if (orders.isEmpty) {
          return const Center(child: Text('No orders yet'));
        }
        return ListView(
          children: [
            for (final o in orders)
              Card(
                child: ListTile(
                  title: Text('₹${o['total']}  •  ${o['status']}'),
                  subtitle: Text([
                    for (final item in o['items'] as List)
                      '${item['name']} x ${item['quantity']}',
                  ].join('\n')),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _profileTab() {
    return StreamBuilder(
      stream: _profile,
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          children: [
            for (final (label, key) in const [
              ('Name', 'name'),
              ('Business', 'businessName'),
              ('Phone', 'phone'),
              ('Email', 'email'),
              ('Status', 'status'),
            ])
              ListTile(title: Text(label), subtitle: Text('${data[key]}')),
          ],
        );
      },
    );
  }
}
