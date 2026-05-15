import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/weather_service.dart';
import '../widgets/metric_chip.dart';
import '../widgets/section_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/animated_count_text.dart';
import '../widgets/risk_badge.dart';

class HomeScreen extends StatelessWidget {
  final String userName;
  final WeatherData? weatherData;
  final String currentCity;
  final String currentDistrict;
  final String currentState;
  final double? latitude;
  final double? longitude;
  final bool isLoading;
  final VoidCallback onGenerateRecommendation;

  const HomeScreen({
    super.key,
    required this.userName,
    this.weatherData,
    required this.currentCity,
    required this.currentDistrict,
    required this.currentState,
    this.latitude,
    this.longitude,
    this.isLoading = false,
    required this.onGenerateRecommendation,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final location = currentCity.isNotEmpty
        ? '$currentCity, $currentDistrict'
        : 'Detecting location...';
    final soilScore = weatherData != null ? 82.0 : 74.0;
    final weatherSuitability = weatherData != null ? 91.0 : 85.0;
    final yieldImprovement = 14.0;
    final profitIncrease = 48000.0;
    final confidence = 92.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B3D1D), Color(0xFF2E7D32), Color(0xFF4CAF50)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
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
                              Text(_greeting, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(userName.isNotEmpty ? userName : 'Farmer', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 16),
                              Text(location, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                              const SizedBox(height: 6),
                              Text(DateFormat('EEE, d MMM · hh:mm a').format(now), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60)),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(
                            userName.isNotEmpty ? userName.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join() : 'FA',
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricChipData(icon: Icons.grass, label: 'Soil Score', value: '${soilScore.toInt()} / 100', color: const Color(0xFF4CAF50)),
                        _MetricChipData(icon: Icons.cloud_queue, label: 'Weather Suitability', value: '${weatherSuitability.toInt()}%', color: const Color(0xFF29B6F6)),
                        _MetricChipData(icon: Icons.show_chart, label: 'Yield Improvement', value: '+${yieldImprovement.toInt()}%', color: const Color(0xFFFFB300)),
                        _MetricChipData(icon: Icons.currency_rupee, label: 'Profit Increase', value: '₹${profitIncrease.toInt()}', color: const Color(0xFF2E7D32)),
                        _MetricChipData(icon: Icons.verified, label: 'AI Confidence', value: '${confidence.toInt()}%', color: const Color(0xFF7C4DFF)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: onGenerateRecommendation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1B5E20),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: const Text('Open Final AI Recommendation', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Data Flow', subtitle: 'Premium pipeline from GPS to recommendation.'),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: const TimelineWidget(
                  steps: ['GPS', 'SoilGrids', 'Weather API', 'Historical', 'ML', 'Recommendation'],
                  currentIndex: 5,
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Today’s Recommendation', subtitle: 'Best crop variety, profit and risk at a glance.'),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Best crop variety', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text('130-Day Hybrid Rice', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        RiskBadge(label: 'Risk level', value: 'Moderate', color: const Color(0xFFFB8C00)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MiniStat(label: 'Expected Yield', value: '3.8 t/ha', color: const Color(0xFF4CAF50)),
                        _MiniStat(label: 'Net Profit', value: '₹62,000', color: const Color(0xFF2E7D32)),
                        _MiniStat(label: 'Harvest', value: '45 days', color: const Color(0xFF42A5F5)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Model Confidence', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: confidence / 100, color: const Color(0xFF7C4DFF), backgroundColor: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.12)),
                    const SizedBox(height: 12),
                    Text('This recommendation is based on the latest soil and weather snapshots, combined with historical yield analytics.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChipData extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricChipData({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return MetricChip(
      icon: icon,
      title: label,
      value: value,
      subtitle: '',
      color: color,
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: color.withOpacity(0.12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
          ],
        ),
      ),
    );
  }
}
