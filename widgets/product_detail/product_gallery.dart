
import 'package:flutter/material.dart';

class ProductGallery extends StatelessWidget {
  final List<String> images;
  final PageController controller;
  final int selectedIndex;
  final Function(int) onThumbTap;

  const ProductGallery({
    super.key,
    required this.images,
    required this.controller,
    required this.selectedIndex,
    required this.onThumbTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 380,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: images.length,
              itemBuilder: (_, i) => Image.network(images[i], fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => onThumbTap(i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selectedIndex == i
                          ? Colors.orange
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: Image.network(images[i], width: 56),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}