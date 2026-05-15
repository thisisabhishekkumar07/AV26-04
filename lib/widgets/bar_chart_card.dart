import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BarChartCard extends StatelessWidget {
  final String title;
  final List<double> values;
  final List<String> labels;
  final Color color;

  const BarChartCard({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    this.color = const Color(0xFF1B5E20),
  });

  @override
  Widget build(BuildContext context) {
    final maxY = values.isNotEmpty ? values.reduce((a, b) => a > b ? a : b) * 1.2 : 10.0;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(color: Theme.of(context).colorScheme.shadow.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: true, drawHorizontalLine: true, getDrawingHorizontalLine: (value) => FlLine(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.08), strokeWidth: 1)),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text(value.toStringAsFixed(0), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)))),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 36, getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    final label = index >= 0 && index < labels.length ? labels[index] : '';
                    return SideTitleWidget(meta: meta, child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)));
                  })),
                ),
                maxY: maxY.clamp(10.0, double.infinity),
                barGroups: List.generate(values.length, (index) {
                  return BarChartGroupData(
                    x: index,
                    barsSpace: 6,
                    barRods: [BarChartRodData(toY: values[index], color: color, width: 18, borderRadius: BorderRadius.circular(14))],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
