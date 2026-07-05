import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_providers.dart';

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

class RecommendationsScreen extends ConsumerWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backendHealth = ref.watch(backendHealthProvider);
    final apiBaseUrl = ref.watch(apiBaseUrlProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(backendHealthProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BackendStatus(apiBaseUrl: apiBaseUrl, health: backendHealth),
            const Spacer(),
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'Waiting for ingested data',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _BackendStatus extends StatelessWidget {
  const _BackendStatus({required this.apiBaseUrl, required this.health});

  final String apiBaseUrl;
  final AsyncValue<Object?> health;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = health.when(
      data: (value) => _StatusView(
        icon: Icons.check_circle_outline,
        color: Colors.green.shade700,
        label: 'Backend online',
      ),
      error: (error, stackTrace) => _StatusView(
        icon: Icons.error_outline,
        color: colorScheme.error,
        label: 'Backend unavailable',
      ),
      loading: () => _StatusView(
        icon: Icons.sync,
        color: colorScheme.primary,
        label: 'Checking backend',
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(status.icon, color: status.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    apiBaseUrl,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusView {
  const _StatusView({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;
}
