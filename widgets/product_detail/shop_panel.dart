import 'package:flutter/material.dart';

class ShopPanel extends StatelessWidget {
  final Map<String, dynamic>? shop;
  final int shopProductCount;

  const ShopPanel({
    super.key,
    required this.shop,
    required this.shopProductCount,
  });

  @override
  Widget build(BuildContext context) {
    if (shop == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          CircleAvatar(radius: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shop!['shopName'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  '⭐ ${shop!['rating'] ?? '—'} | $shopProductCount sản phẩm',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(onPressed: () {}, child: const Text('Xem shop'))
        ]),
      ),
    );
  }
}