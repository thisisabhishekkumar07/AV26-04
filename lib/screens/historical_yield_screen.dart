import 'package:flutter/material.dart';
import '../widgets/section_header.dart';
import '../widgets/line_chart_card.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/insight_card.dart';

class HistoricalYieldScreen extends StatelessWidget {
  const HistoricalYieldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const yieldTrend = [2.1, 2.4, 2.8, 3.1, 2.9, 3.4, 3.0, 3.6];
    const stabilityTrend = [72.0, 76.0, 81.0, 78.0, 84.0, 86.0, 83.0, 88.0];
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Historical Yield',
                subtitle: 'Review crop performance, stability and planting signals.',
              ),
              const SizedBox(height: 18),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Yield performance over the last 8 seasons', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      LineChartCard(
                        title: 'Yield Trend',
                        values: yieldTrend,
                        labels: const ['17', '18', '19', '20', '21', '22', '23', '24'],
                        color: const Color(0xFF1B5E20),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _buildKpiCard(context, '5-Year Average', '3.1 t/ha', const Color(0xFF26A69A)),
                  _buildKpiCard(context, 'Best Yield', '4.2 t/ha', const Color(0xFF0288D1)),
                  _buildKpiCard(context, 'Worst Yield', '1.8 t/ha', const Color(0xFFF9A825)),
                  _buildKpiCard(context, 'Stability Score', '82%', const Color(0xFF6A1B9A)),
                ],
              ),
              const SizedBox(height: 24),
              BarChartCard(
                title: 'Stability & Consistency',
                values: stabilityTrend,
                labels: const ['17', '18', '19', '20', '21', '22', '23', '24'],
                color: const Color(0xFF6A1B9A),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Key Insights', subtitle: 'Actionable conclusions from historical performance.'),
              const SizedBox(height: 14),
              const InsightCard(
                title: 'Medium-duration crops shine best',
                subtitle: 'Steady rainfall during mid-season supported higher yields and less variability.',
                icon: Icons.terrain,
              ),
              const SizedBox(height: 14),
              const InsightCard(
                title: 'Irrigation improved stability',
                subtitle: 'Fields with regular drip or sprinkler irrigation saw stronger performance.',
                icon: Icons.water_drop,
              ),
              const SizedBox(height: 14),
              const InsightCard(
                title: 'Soil health drove consistency',
                subtitle: 'Higher organic carbon and balanced NPK correlated with top farm outcomes.',
                icon: Icons.grass,
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Recommended Sowing Period', subtitle: 'Based on past harvests and climate patterns.'),
              const SizedBox(height: 14),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'July to September is the most reliable sowing window, with stable rainfall and reduced heat risk expected for the next crop cycle.',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(BuildContext context, String title, String value, Color accent) {
    return SizedBox(
      width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, color: accent)),
            ],
          ),
        ),
      ),
    );
  }
}
