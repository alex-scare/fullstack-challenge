import 'package:challenge_api/api.dart';
import 'package:flutter/material.dart';

class RecommendationTile extends StatelessWidget {
  const RecommendationTile({required this.row, super.key});

  final RecommendationRow row;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final action = _recommendationAction(colorScheme, row.recommendedQuantity);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: action.accentColor, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          row.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _ActionBadge(action: action),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (row.isBio)
                    _MetadataItem(
                      icon: Icons.eco,
                      text: 'Bio',
                      color: Colors.green.shade700,
                      semanticLabel: 'Bio product',
                    ),
                  _MetadataItem(
                    icon: Icons.inventory_2_outlined,
                    text: 'Stock ${_formatQuantity(row.inventoryQuantity)}',
                    color: colorScheme.onSurfaceVariant,
                    semanticLabel:
                        'Current inventory ${_formatQuantity(row.inventoryQuantity)}',
                  ),
                  _MetadataItem(
                    icon: Icons.local_shipping_outlined,
                    text: 'Arrives ${_formatShortDate(row.deliveryDay)}',
                    color: colorScheme.onSurfaceVariant,
                    semanticLabel:
                        'Delivery day ${_formatReadableDate(row.deliveryDay)}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBadge extends StatelessWidget {
  const _ActionBadge({required this.action});

  final _RecommendationAction action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: action.semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: action.backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(action.icon, size: 18, color: action.foregroundColor),
              const SizedBox(width: 6),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  color: action.foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataItem extends StatelessWidget {
  const _MetadataItem({
    required this.icon,
    required this.text,
    required this.color,
    required this.semanticLabel,
  });

  final IconData icon;
  final String text;
  final Color color;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: semanticLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _RecommendationAction {
  const _RecommendationAction({
    required this.label,
    required this.semanticLabel,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final String semanticLabel;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final Color foregroundColor;
}

_RecommendationAction _recommendationAction(
  ColorScheme colorScheme,
  int quantity,
) {
  if (quantity > 0) {
    final formattedQuantity = _formatQuantity(quantity);
    return _RecommendationAction(
      label: 'Order $formattedQuantity',
      semanticLabel: 'Order $formattedQuantity units',
      icon: Icons.add_shopping_cart_outlined,
      accentColor: colorScheme.primary,
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
    );
  }

  if (quantity < 0) {
    final formattedQuantity = _formatQuantity(quantity.abs());
    return _RecommendationAction(
      label: 'Surplus $formattedQuantity',
      semanticLabel: '$formattedQuantity units over target',
      icon: Icons.remove_circle_outline,
      accentColor: colorScheme.tertiary,
      backgroundColor: colorScheme.tertiaryContainer,
      foregroundColor: colorScheme.onTertiaryContainer,
    );
  }

  return _RecommendationAction(
    label: 'No order',
    semanticLabel: 'No order recommended',
    icon: Icons.check_circle_outline,
    accentColor: colorScheme.outline,
    backgroundColor: colorScheme.surfaceContainerHighest,
    foregroundColor: colorScheme.onSurfaceVariant,
  );
}

String _formatShortDate(DateTime value) {
  final utc = value.toUtc();
  return '${_monthNames[utc.month - 1]} ${utc.day}';
}

String _formatReadableDate(DateTime value) {
  final utc = value.toUtc();
  return '${_monthNames[utc.month - 1]} ${utc.day}, ${utc.year}';
}

String _formatQuantity(num value) {
  final doubleValue = value.toDouble();
  if (doubleValue == doubleValue.roundToDouble()) {
    return doubleValue.toInt().toString();
  }

  return doubleValue.toStringAsFixed(1);
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
