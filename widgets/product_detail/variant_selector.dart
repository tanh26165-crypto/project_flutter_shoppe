
import 'package:flutter/material.dart';

class VariantSelector extends StatelessWidget {
  final Map<String, Map<String, String>> variantAttributesMap;
  final Map<String, String> selectedAttributes;
  final Function(String, String) onSelect;

  const VariantSelector({
    super.key,
    required this.variantAttributesMap,
    required this.selectedAttributes,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final attrs = <String, Set<String>>{};
    variantAttributesMap.values.forEach((m) {
      m.forEach((k, v) => attrs.putIfAbsent(k, () => {}).add(v));
    });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: attrs.entries.map((e) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: e.value.map((v) {
                  final sel = selectedAttributes[e.key] == v;
                  return ChoiceChip(
                    label: Text(v),
                    selected: sel,
                    selectedColor: Colors.orange.shade100,
                    onSelected: (_) => onSelect(e.key, v),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          );
        }).toList(),
      ),
    );
  }
}