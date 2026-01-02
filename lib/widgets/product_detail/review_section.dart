import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class ReviewSection extends StatelessWidget {
  final Map<String, dynamic> reviewsData;

  const ReviewSection({super.key, required this.reviewsData});

  @override
  Widget build(BuildContext context) {
    final list = reviewsData['data'] ?? [];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Đánh giá khách hàng',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const Text('Chưa có đánh giá'),
          ...list.map<Widget>((r) => ListTile(
                title: Text(r['userName'] ?? 'Người dùng'),
                subtitle: Text(r['comment'] ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    5,
                    (i) => Icon(Icons.star,
                        size: 14,
                        color: i < (r['rating'] ?? 0)
                            ? Colors.orange
                            : Colors.grey),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}