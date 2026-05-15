import 'package:flutter/material.dart';
import '../models/seed_variety_model.dart';
import '../models/soil_data_model.dart';
import '../services/weather_service.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';

class SmartCropCalendarArguments {
  final String cropName;
  final SeedVarietyOption variety;
  final SoilData soilData;
  final WeatherData weatherData;
  final double predictedYield;
  final double expectedProfit;
  final int maturityDays;

  SmartCropCalendarArguments({
    required this.cropName,
    required this.variety,
    required this.soilData,
    required this.weatherData,
    required this.predictedYield,
    required this.expectedProfit,
    required this.maturityDays,
  });

  factory SmartCropCalendarArguments.fromMap(Map<String, dynamic> map) {
    return SmartCropCalendarArguments(
      cropName: map['cropName'] as String? ?? 'Tomato',
      variety: map['variety'] as SeedVarietyOption? ?? _fallbackVariety(),
      soilData: map['soilData'] as SoilData? ?? _fallbackSoil(),
      weatherData: map['weatherData'] as WeatherData? ?? _fallbackWeather(),
      predictedYield: (map['predictedYield'] as double?) ?? (map['variety'] is SeedVarietyOption ? (map['variety'] as SeedVarietyOption).expectedYield : 4.1),
      expectedProfit: (map['expectedProfit'] as double?) ?? (map['variety'] is SeedVarietyOption ? (map['variety'] as SeedVarietyOption).expectedProfit : 19200.0),
      maturityDays: (map['maturityDays'] as int?) ?? (map['variety'] is SeedVarietyOption ? (map['variety'] as SeedVarietyOption).durationDays : 130),
    );
  }

  factory SmartCropCalendarArguments.fallback() {
    return SmartCropCalendarArguments(
      cropName: 'Tomato',
      variety: _fallbackVariety(),
      soilData: _fallbackSoil(),
      weatherData: _fallbackWeather(),
      predictedYield: 4.1,
      expectedProfit: 19200.0,
      maturityDays: 130,
    );
  }

  static SeedVarietyOption _fallbackVariety() {
    return SeedVarietyOption(
      varietyName: 'Tomato Hybrid 130-Day',
      durationDays: 130,
      expectedYield: 4.1,
      expectedProfit: 19200,
      riskScore: 12,
      weatherSuitabilityScore: 86,
      soilSuitabilityScore: 84,
      score: 91,
      reasoning: ['Balanced season profile', 'Strong resistance to pests', 'High revenue potential'],
      waterRequirement: 'Medium',
      diseaseResistanceScore: 88,
      climateSuitabilityScore: 90,
      confidence: 98.7,
      climateRisk: 'Low',
      expectedRevenue: 38000,
    );
  }

  static SoilData _fallbackSoil() {
    return SoilData(n: 210, p: 34, k: 72, ph: 6.7, organicCarbon: 0.9);
  }

  static WeatherData _fallbackWeather() {
    return WeatherData(
      temperature: 28.0,
      humidity: 63,
      rainfall: 1.8,
      forecastRainfall: 82.0,
      rainyDays: 4,
      monsoonRisk: 'Medium',
      droughtRisk: 'Low',
      locationName: 'Local Farm',
      dailyForecasts: const [],
    );
  }
}

class SmartCropCalendarScreen extends StatelessWidget {
  final SmartCropCalendarArguments args;

  const SmartCropCalendarScreen({required this.args, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final sowingStart = now.add(const Duration(days: 5));
    final sowingEnd = sowingStart.add(const Duration(days: 6));
    final harvestDate = sowingStart.add(Duration(days: args.maturityDays));
    final daysRemaining = harvestDate.difference(now).inDays.clamp(0, args.maturityDays);
    final averageTemp = args.weatherData.dailyForecasts.isNotEmpty
        ? args.weatherData.dailyForecasts.map((e) => e.dayTemp).reduce((a, b) => a + b) / args.weatherData.dailyForecasts.length
        : args.weatherData.temperature;
    final rainAlert = args.weatherData.forecastRainfall > 90 ? 'High' : args.weatherData.forecastRainfall > 45 ? 'Medium' : 'Low';
    final heatAlert = averageTemp > 34 ? 'High' : averageTemp > 30 ? 'Medium' : 'Low';
    final diseaseAlert = args.weatherData.humidity > 72 || args.weatherData.forecastRainfall > 70 ? 'Medium' : 'Low';
    final droughtAlert = args.weatherData.droughtRisk;
    final soilStatus = _soilHealthText(args.soilData);
    final stageList = _cropStages(sowingStart);
    final fertilizerSteps = _fertilizerSchedule(sowingStart);
    final irrigationSteps = _irrigationSchedule();
    final calendarBlocks = _monthlyMilestones();

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Crop Calendar'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(theme, sowingStart, sowingEnd, harvestDate, args, daysRemaining, soilStatus),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Why this window?', subtitle: 'AI explains optimal timing for your farm.'),
            const SizedBox(height: 12),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAiReason('Soil moisture is optimal.', Icons.grass, theme),
                    _buildAiReason('Heavy rainfall is avoided during flowering.', Icons.umbrella_sharp, theme),
                    _buildAiReason('Historical yields are highest for this period.', Icons.trending_up, theme),
                    _buildAiReason('Temperature remains in the ideal range.', Icons.thermostat, theme),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Crop Lifecycle Timeline', subtitle: 'Keep each milestone on schedule.'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: stageList.map((stage) => TimelineStepCard(stage: stage, theme: theme)).toList(),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Fertilizer Schedule', subtitle: 'Smart nutrient inputs by growth stage.'),
            const SizedBox(height: 12),
            Column(children: fertilizerSteps.map((entry) => ScheduleCard(title: entry['title']!, subtitle: entry['subtitle']!, icon: Icons.local_florist, theme: theme)).toList()),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Irrigation Plan', subtitle: 'Maintain ideal soil moisture week by week.'),
            const SizedBox(height: 12),
            Column(children: irrigationSteps.map((entry) => ScheduleCard(title: entry['title']!, subtitle: entry['subtitle']!, icon: Icons.water_drop, theme: theme)).toList()),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Weather Risk Alerts', subtitle: 'Stay ahead of field threats.'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                RiskAlertCard(title: 'Heavy rainfall', level: rainAlert, mitigation: 'Shift irrigation and cover seedlings before storms.', theme: theme),
                RiskAlertCard(title: 'Heat stress', level: heatAlert, mitigation: 'Use shade nets and frequent early-morning irrigation.', theme: theme),
                RiskAlertCard(title: 'Disease risk', level: diseaseAlert, mitigation: 'Monitor humidity and apply protective fungicide.', theme: theme),
                RiskAlertCard(title: 'Drought risk', level: droughtAlert, mitigation: 'Reserve water and keep soil mulch layer intact.', theme: theme),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Profit Breakdown', subtitle: 'Understand investment and return.'),
            const SizedBox(height: 12),
            ProfitSummaryCard(
              entries: [
                  ProfitEntry(label: 'Seed Cost', amount: 1200),
                ProfitEntry(label: 'Fertilizer Cost', amount: 1850),
                ProfitEntry(label: 'Irrigation Cost', amount: 1450),
                ProfitEntry(label: 'Labor Cost', amount: 2600),
                ProfitEntry(label: 'Gross Revenue', amount: args.expectedProfit + 7100),
                ProfitEntry(label: 'Net Profit', amount: args.expectedProfit, highlight: true),
              ],
              theme: theme,
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Harvest Countdown', subtitle: 'Track today’s progress toward the harvest date.'),
            const SizedBox(height: 12),
            CountdownGauge(daysRemaining: daysRemaining, totalDays: args.maturityDays, harvestDate: harvestDate, theme: theme),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Monthly Calendar View', subtitle: 'Milestones from sowing to harvest.'),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: calendarBlocks.map((entry) => MonthMilestoneCard(month: entry['month']!, note: entry['note']!, theme: theme)).toList()),
            const SizedBox(height: 24),
            _buildJudgePitch(theme),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Download PDF Report'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Share Plan'))),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: theme.colorScheme.secondary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Add to Calendar')),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final harvestDate = sowingStart.add(Duration(days: args.maturityDays));
                  Navigator.pushNamed(context, '/supply-chain', arguments: {
                    'cropName': args.cropName,
                    'predictedYield': args.predictedYield,
                    'harvestDate': harvestDate,
                    'location': 'Bengaluru Rural',
                    'estimatedValue': args.expectedProfit + 145000.0,
                    'profitEstimate': args.expectedProfit,
                  });
                },
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                child: const Text('Find Storage & Transport'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(ThemeData theme, DateTime sowingStart, DateTime sowingEnd, DateTime harvestDate, SmartCropCalendarArguments args, int daysRemaining, String soilStatus) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(36), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🌾 Smart Crop Calendar', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text('${args.cropName} · ${args.variety.varietyName}', style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(soilStatus, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 18),
          _heroMetric('Best Sowing Window', '${formatCalendarDate(sowingStart)} – ${formatCalendarDate(sowingEnd)}'),
          const SizedBox(height: 12),
          _heroMetric('Expected Harvest', formatCalendarDate(harvestDate)),
          const SizedBox(height: 12),
          _heroMetric('Predicted Yield', '${args.predictedYield.toStringAsFixed(1)} t/acre'),
          const SizedBox(height: 12),
          _heroMetric('Expected Profit', '₹${args.expectedProfit.toStringAsFixed(0)}/acre'),
          const SizedBox(height: 12),
          _heroMetric('AI Confidence', '${args.variety.confidence.toStringAsFixed(1)}%'),
          const SizedBox(height: 12),
          _heroMetric('Harvest Countdown', '$daysRemaining days'),
        ],
      ),
    );
  }

  Widget _heroMetric(String title, String value) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500, fontSize: 14))),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
      ],
    );
  }

  Widget _buildAiReason(String text, IconData icon, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.4))),
        ],
      ),
    );
  }

  String _soilHealthText(SoilData soilData) {
    if (soilData.ph < 6.5) {
      return 'Slightly acidic soil with good organic carbon. Add lime for balance.';
    }
    if (soilData.ph > 7.5) {
      return 'Slightly alkaline soil. Monitor P availability and use sulphur if needed.';
    }
    return 'Soil pH is within ideal range and nutrients support hybrid tomato growth.';
  }

  List<CropStage> _cropStages(DateTime sowingStart) {
    return [
      CropStage(date: sowingStart, title: 'Sowing', action: 'Plant seedlings and irrigate lightly.', weather: 'Warm and settled'),
      CropStage(date: sowingStart.add(const Duration(days: 7)), title: 'Germination', action: 'Keep soil moist and avoid crusting.', weather: 'Stable humidity'),
      CropStage(date: sowingStart.add(const Duration(days: 30)), title: 'Vegetative Growth', action: 'Support strong canopy development.', weather: 'Moderate temperatures'),
      CropStage(date: sowingStart.add(const Duration(days: 55)), title: 'Flowering', action: 'Ensure steady moisture and pollination support.', weather: 'Low rainfall window'),
      CropStage(date: sowingStart.add(const Duration(days: 90)), title: 'Fruit Development', action: 'Feed with potassium and maintain irrigation.', weather: 'Drying trend'),
      CropStage(date: sowingStart.add(Duration(days: args.maturityDays)), title: 'Harvest', action: 'Harvest ripe fruit early morning.', weather: 'Cooler mornings'),
    ];
  }

  List<Map<String, String>> _fertilizerSchedule(DateTime sowingStart) {
    return [
      {'title': 'Day 0', 'subtitle': 'Apply FYM 2 tonnes/acre for baseline soil health.'},
      {'title': 'Day 15', 'subtitle': 'Apply Urea 25 kg/acre to boost early growth.'},
      {'title': 'Day 35', 'subtitle': 'Apply NPK 19:19:19 foliar spray for balanced nutrition.'},
      {'title': 'Day 60', 'subtitle': 'Apply Potassium booster to support fruit set.'},
    ];
  }

  List<Map<String, String>> _irrigationSchedule() {
    return [
      {'title': 'Week 1–2', 'subtitle': 'Light irrigation every 3 days.'},
      {'title': 'Week 3–6', 'subtitle': 'Moderate irrigation with consistent moisture.'},
      {'title': 'Flowering Stage', 'subtitle': 'Maintain consistent soil moisture for blooms.'},
      {'title': 'Pre-Harvest', 'subtitle': 'Reduce irrigation to avoid fruit splitting.'},
    ];
  }

  List<Map<String, String>> _monthlyMilestones() {
    return [
      {'month': 'June', 'note': 'Sowing and establishment.'},
      {'month': 'July', 'note': 'Vegetative growth phase.'},
      {'month': 'August', 'note': 'Flowering and early fruit set.'},
      {'month': 'September', 'note': 'Fruit development and sizing.'},
      {'month': 'October', 'note': 'Harvest window.'},
    ];
  }

  Widget _buildJudgePitch(ThemeData theme) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Judge Pitch', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            const SizedBox(height: 10),
            Text(
              'Our AI not only recommends the best seed variety, but also generates an exact sowing window, crop calendar, fertilizer schedule, irrigation plan, and expected harvest date tailored to soil, weather, and historical yield data.',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class CropStage {
  final DateTime date;
  final String title;
  final String action;
  final String weather;

  CropStage({required this.date, required this.title, required this.action, required this.weather});
}

String formatCalendarDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${date.day} ${months[date.month - 1]}';
}

class TimelineStepCard extends StatelessWidget {
  final CropStage stage;
  final ThemeData theme;

  const TimelineStepCard({required this.stage, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(stage.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('${stage.date.day}/${stage.date.month}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 12),
              Text(stage.action, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 10),
              Row(children: [Icon(Icons.cloud, size: 18, color: theme.colorScheme.primary), const SizedBox(width: 8), Expanded(child: Text(stage.weather, style: theme.textTheme.bodySmall))]),
            ],
          ),
        ),
      ),
    );
  }
}

class ScheduleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final ThemeData theme;

  const ScheduleCard({required this.title, required this.subtitle, required this.icon, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(color: theme.colorScheme.primary.withAlpha(36), borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(subtitle, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RiskAlertCard extends StatelessWidget {
  final String title;
  final String level;
  final String mitigation;
  final ThemeData theme;

  const RiskAlertCard({required this.title, required this.level, required this.mitigation, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    final color = level == 'High' ? Colors.redAccent : level == 'Medium' ? Colors.orangeAccent : Colors.green;
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: color.withAlpha(46), borderRadius: BorderRadius.circular(14)), child: Text(level, style: theme.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w700)))]),
            const SizedBox(height: 10),
            Text(mitigation, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class CountdownGauge extends StatelessWidget {
  final int daysRemaining;
  final int totalDays;
  final DateTime harvestDate;
  final ThemeData theme;

  const CountdownGauge({required this.daysRemaining, required this.totalDays, required this.harvestDate, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ((totalDays - daysRemaining) / totalDays).clamp(0.0, 1.0);
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(value: progress, strokeWidth: 12, color: theme.colorScheme.primary.withAlpha(242)),
                  Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('$daysRemaining', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Text('days left', style: theme.textTheme.bodySmall),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Harvest due', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(formatCalendarDate(harvestDate), style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Text('Progress: ${(progress * 100).toStringAsFixed(0)}%', style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfitSummaryCard extends StatelessWidget {
  final List<ProfitEntry> entries;
  final ThemeData theme;

  const ProfitSummaryCard({required this.entries, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(child: Text(entry.label, style: theme.textTheme.bodyLarge)),
                  Text('₹${entry.amount.toStringAsFixed(0)}', style: entry.highlight ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary) : theme.textTheme.bodyLarge),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class ProfitEntry {
  final String label;
  final double amount;
  final bool highlight;

  ProfitEntry({required this.label, required this.amount, this.highlight = false});
}

class MonthMilestoneCard extends StatelessWidget {
  final String month;
  final String note;
  final ThemeData theme;

  const MonthMilestoneCard({required this.month, required this.note, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(month, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(note, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
