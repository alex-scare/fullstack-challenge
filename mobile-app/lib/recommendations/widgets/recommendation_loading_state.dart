import 'package:flutter/material.dart';

class RecommendationLoadingState extends StatelessWidget {
  const RecommendationLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Loading recommendations'),
        ],
      ),
    );
  }
}
