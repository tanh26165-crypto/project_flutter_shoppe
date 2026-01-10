import 'package:flutter/material.dart';
import 'package:project4/services/wish_list_service.dart';


class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Favorites'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: WishListService().getWishlist(),
        builder: (context, snapshot) {
          // ⏳ Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (!snapshot.hasData || snapshot.data!['success'] != true) {
            return const Center(child: Text('Không tải được wishlist'));
          }

          final data = snapshot.data!['data'];
          final List items = data['wishlistItems'] ?? [];
          final Map priceMap = data['priceMap'] ?? {};

          if (items.isEmpty) {
            return const Center(child: Text('Wishlist trống'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final productId = item['productId'];
              final price = priceMap[productId.toString()] ?? 0;

              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                            image: item['thumbnail'] != null
                                ? DecorationImage(
                                    image: NetworkImage(item['thumbnail']),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: item['thumbnail'] == null
                              ? const Center(
                                  child: Icon(Icons.image,
                                      size: 50, color: Colors.grey),
                                )
                              : null,
                        ),

                        /// ❤️ Remove wishlist
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            onTap: () async {
                              await WishListService()
                                  .removeWishlistByProduct(productId);

                              // reload page
                              (context as Element).reassemble();
                            },
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.favorite,
                                  color: Colors.red.shade400, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['productName'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),

                          /// 💰 Price
                          Text(
                            '₫${price.toString()}',
                            style: const TextStyle(
                              color: Color(0xFFEE4D2D),
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  size: 12, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text(
                                '${item['rating'] ?? 0}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sold ${item['sold'] ?? 0}',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}