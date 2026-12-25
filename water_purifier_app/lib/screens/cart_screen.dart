import 'package:flutter/material.dart';

import '../providers/cart_provider.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.items.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    for (final entry in cart.items.entries)
                      ListTile(
                        leading: SizedBox(
                          width: 56,
                          child: ProductImage(url: entry.key.imageUrl),
                        ),
                        title: Text(entry.key.name),
                        subtitle: Text('₹${entry.key.price}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => cart.decrease(entry.key),
                            ),
                            Text('${entry.value}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => cart.add(entry.key),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => cart.remove(entry.key),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Total: ₹${cart.total}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CheckoutScreen()),
                    ),
                    child: const Text('Checkout'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
