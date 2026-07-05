import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'recommendations/recommendations_screen.dart';

void main() {
  runApp(const ProviderScope(child: ChallengeMobileApp()));
}

class ChallengeMobileApp extends StatelessWidget {
  const ChallengeMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Order Recommendations',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const RecommendationsScreen(),
    );
  }
}
