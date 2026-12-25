import 'package:flutter/material.dart';
import '../widgets/product_image.dart';

class ProductImage extends StatelessWidget {
  final String url;

  const ProductImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.water_drop, size: 64, color: Colors.blue);
    if (url.isEmpty) return fallback;
    return Image.network(
      url.replaceFirst('/upload/', '/upload/w_600,q_auto,f_auto/'),
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const CircularProgressIndicator(),
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}