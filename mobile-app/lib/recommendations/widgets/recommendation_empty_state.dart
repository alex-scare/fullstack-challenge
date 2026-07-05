import 'package:flutter/material.dart';

class RecommendationEmptyState extends StatelessWidget {
  const RecommendationEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 48),
          SizedBox(height: 8),
          Text('No recommendations'),
        ],
      ),
    );
  }
}
