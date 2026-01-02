
import 'package:flutter/material.dart';
import 'package:project4/models/product.dart';
import 'package:project4/models/product_variant.dart';

class ProductInfoSection extends StatelessWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final Map<String, dynamic> reviews;

  const ProductInfoSection({
    super.key,
    required this.product,
    required this.selectedVariant,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    final avg = reviews['averageRating'] ?? 0.0;
    final total = reviews['total'] ?? 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(product.name,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.star, color: Colors.orange, size: 16),
          Text(avg.toString()),
          const SizedBox(width: 6),
          Text('($total đánh giá)', style: const TextStyle(color: Colors.grey)),
        ]),
        const SizedBox(height: 12),
        Text(
          '₫${(selectedVariant?.price ?? product.price)?.toStringAsFixed(0)}',
          style: const TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red),
        ),
      ]),
    );
  }
}