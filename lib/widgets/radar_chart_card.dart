import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class RadarChartCard extends StatelessWidget {
  final String title;
  final List<double> values;
  final List<String> labels;
  final Color color;

  const RadarChartCard({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    this.color = const Color(0xFF1B5E20),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Normalize values to a 0–100 scale if they are larger.
    final normalizedValues = values.map((v) {
      if (v.isNaN || v.isInfinite) return 0.0;
      if (v > 100) return 100.0;
      if (v < 0) return 0.0;
      return v;
    }).toList();

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 280,
              child: RadarChart(
                RadarChartData(
                  radarShape: RadarShape.polygon,
                  tickCount: 5,
                  ticksTextStyle: theme.textTheme.bodySmall ?? const TextStyle(),
                  tickBorderData: BorderSide(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                  ),
                  gridBorderData: BorderSide(
                    color: theme.colorScheme.outline.withOpacity(0.3),
                  ),
                  borderData: FlBorderData(show: false),
                  titleTextStyle: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ) ??
                      const TextStyle(fontWeight: FontWeight.w600),
                  titlePositionPercentageOffset: 0.15,
                  getTitle: (index, angle) {
                    return RadarChartTitle(
                      text: index < labels.length ? labels[index] : '',
                    );
                  },
                  dataSets: [
                    RadarDataSet(
                      dataEntries: normalizedValues
                          .map((value) => RadarEntry(value: value))
                          .toList(),
                      fillColor:
                          theme.colorScheme.primary.withOpacity(0.25),
                      borderColor: theme.colorScheme.primary,
                      borderWidth: 3,
                      entryRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(labels.length, (index) {
                final value =
                    index < values.length ? values[index].toStringAsFixed(1) : '-';
                return Chip(
                  label: Text('${labels[index]}: $value'),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}