

// Tab Mall
import 'package:flutter/material.dart';

class MallTab extends StatefulWidget {
  const MallTab({super.key});

  @override
  State<MallTab> createState() => _MallTab();
}

class _MallTab extends State<MallTab>  {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        title: const Text('Shopee Mall'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: Text('Banner Mall', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(height: 16),
          const Text('Thương Hiệu Chính Hãng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            children: List.generate(6, (i) => _buildBrandCard('Brand ${i + 1}')),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandCard(String name) {
    return Card(
      child: Center(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
    );
  }
}