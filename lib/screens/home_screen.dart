// import 'package:flutter/material.dart';
// import '../models/product.dart';
// import '../services/api_service.dart';
// import '../widgets/product_card.dart';
// import 'product_detail.dart';
// import 'cart_screen.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final ApiService _api = ApiService();
//   int _selectedIndex = 0;
//   String _query = '';

//   void _onItemTapped(int idx) {
//     setState(() => _selectedIndex = idx);
//     // For now we only support Home; other tabs are placeholders
//     if (idx != 0) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tab ${idx} tapped (placeholder)')));
//     }
//   }

//   void _openCart() {
//     Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
//   }

//   void _openChat() {
//     Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _ChatScreen()));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Home'),
//         actions: [
//           IconButton(onPressed: _openChat, icon: const Icon(Icons.chat_bubble_outline)),
//           IconButton(onPressed: _openCart, icon: const Icon(Icons.shopping_cart_outlined)),
//         ],
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(60),
//           child: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     onChanged: (v) => setState(() => _query = v),
//                     decoration: InputDecoration(
//                       filled: true,
//                       fillColor: Colors.white,
//                       hintText: 'Tìm kiếm sản phẩm...',
//                       prefixIcon: const Icon(Icons.search),
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       body: FutureBuilder<List<Product>>(
//         future: _api.fetchProducts(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Lỗi: ${snapshot.error}'));
//           }
//             final products = snapshot.data ?? [];
//             final filtered = _query.isEmpty
//               ? products
//               : products.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();

//           return Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: GridView.builder(
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 0.65,
//                 crossAxisSpacing: 8,
//                 mainAxisSpacing: 8,
//               ),
//               itemCount: filtered.length,
//               itemBuilder: (context, index) {
//                 final p = filtered[index];
//                 return ProductCard(
//                   product: p,
//                   onTap: () {
//                     Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)));
//                   },
//                   onAddToCart: () {
//                     // Add-to-cart always navigates to detail; variant selection happens there
//                     Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)));
//                   },
//                 );
//               },
//             ),
//           );
//         },
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         onTap: _onItemTapped,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Mall'),
//           BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
//         ],
//       ),
//     );
//   }
// }

// class _ChatScreen extends StatelessWidget {
//   const _ChatScreen();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Chat')),
//       body: const Center(child: Text('Chat (placeholder)')),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:project4/screens/tabs/home_tab.dart';
import 'package:project4/screens/tabs/mall_tab.dart';
import 'package:project4/screens/tabs/notifacations_tab.dart';
import 'package:project4/screens/tabs/profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const MallTab(),
    const NotificationsTab(),
    const ProfileTab(),
  ];

  void _onItemTapped(int idx) {
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFEE4D2D), // Màu cam Shopee
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Mall',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Thông báo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Tôi',
          ),
        ],
      ),
    );
  }
}