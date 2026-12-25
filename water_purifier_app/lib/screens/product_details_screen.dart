import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_image.dart';
import '../models/product.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(height: 260, child: ProductImage(url: product.imageUrl)),
          const SizedBox(height: 24),
          Text(
            product.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Category: ${product.category}'),
          const SizedBox(height: 8),
          Text(
            '₹${product.price}',
            style: const TextStyle(fontSize: 28, color: Color(0xFF1565C0)),
          ),
          const SizedBox(height: 16),
          Text(product.description, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              cart.add(product);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to cart')),
              );
            },
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}