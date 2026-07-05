import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../api/api_providers.dart';

class BackendStatus extends ConsumerWidget {
  const BackendStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final apiBaseUrl = ref.watch(apiBaseUrlProvider);
    final health = ref.watch(backendHealthProvider);
    final status = health.when(
      data: (value) => _StatusView(
        isOnline: true,
        color: CupertinoColors.systemGreen.resolveFrom(context),
        label: 'Backend online',
      ),
      error: (error, stackTrace) => _StatusView(
        isOnline: false,
        color: CupertinoColors.systemRed.resolveFrom(context),
        label: 'Backend unavailable',
      ),
      loading: () => _StatusView(
        isOnline: false,
        color: CupertinoColors.systemRed.resolveFrom(context),
        label: 'Checking backend',
      ),
    );

    return Semantics(
      button: true,
      label: '${status.label}. $apiBaseUrl',
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size.square(44),
        onPressed: () => _showBackendStatusDialog(
          context: context,
          status: status,
          apiBaseUrl: apiBaseUrl,
        ),
        child: SizedBox.square(
          dimension: 28,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Icon(
                  CupertinoIcons.cloud,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
              ),
              Positioned(
                right: 1,
                bottom: 3,
                child: DecoratedBox(
                  key: ValueKey(
                    status.isOnline
                        ? 'backend-status-online'
                        : 'backend-status-offline',
                  ),
                  decoration: BoxDecoration(
                    color: status.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: colorScheme.surface, width: 2),
                  ),
                  child: const SizedBox.square(dimension: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBackendStatusDialog({
    required BuildContext context,
    required _StatusView status,
    required String apiBaseUrl,
  }) {
    showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(status.label),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(apiBaseUrl),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _StatusView {
  const _StatusView({
    required this.isOnline,
    required this.color,
    required this.label,
  });

  final bool isOnline;
  final Color color;
  final String label;
}
