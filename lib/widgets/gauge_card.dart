import 'package:flutter/material.dart';

class GaugeCard extends StatelessWidget {
  final String label;
  final double value;
  final double maxValue;
  final String status;
  final Color color;
  final String unit;

  const GaugeCard({
    super.key,
    required this.label,
    required this.value,
    this.maxValue = 100,
    required this.status,
    this.color = const Color(0xFF1B5E20),
    this.unit = '%',
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (value / maxValue).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: CircularProgressIndicator(
                  value: percentage,
                  strokeWidth: 10,
                  color: color,
                  backgroundColor: color.withOpacity(0.18),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)}$unit',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text('Score', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(status, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color)),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: percentage, color: color, backgroundColor: color.withOpacity(0.15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
