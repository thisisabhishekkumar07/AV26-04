import 'package:flutter/material.dart';
import '../models/seed_variety_model.dart';
import '../widgets/glass_card.dart';
import '../widgets/recommendation_badge.dart';
import '../widgets/section_header.dart';

class VarietyAdvisorScreen extends StatelessWidget {
  const VarietyAdvisorScreen({super.key});

  List<SeedVarietyOption> get _varieties => [
        SeedVarietyOption(
          varietyName: '110-Day Variety',
          durationDays: 110,
          expectedYield: 3.2,
          expectedProfit: 48000,
          riskScore: 18,
          weatherSuitabilityScore: 82,
          soilSuitabilityScore: 80,
          score: 84,
          reasoning: ['Rapid maturity', 'High profit potential', 'Lower water demand'],
          waterRequirement: 'Low',
          diseaseResistanceScore: 72,
          climateSuitabilityScore: 78,
          confidence: 86,
          climateRisk: 'Moderate',
          expectedRevenue: 48000,
        ),
        SeedVarietyOption(
          varietyName: '130-Day Variety',
          durationDays: 130,
          expectedYield: 3.8,
          expectedProfit: 59000,
          riskScore: 14,
          weatherSuitabilityScore: 88,
          soilSuitabilityScore: 86,
          score: 92,
          reasoning: ['Balanced drought tolerance', 'Best overall ROI', 'Strong harvest stability'],
          waterRequirement: 'Medium',
          diseaseResistanceScore: 82,
          climateSuitabilityScore: 84,
          confidence: 94,
          climateRisk: 'Low',
          expectedRevenue: 59000,
        ),
        SeedVarietyOption(
          varietyName: '150-Day Variety',
          durationDays: 150,
          expectedYield: 4.0,
          expectedProfit: 62000,
          riskScore: 22,
          weatherSuitabilityScore: 78,
          soilSuitabilityScore: 82,
          score: 80,
          reasoning: ['High yield in optimal conditions', 'Requires rainfall support', 'Premium variety path'],
          waterRequirement: 'High',
          diseaseResistanceScore: 79,
          climateSuitabilityScore: 76,
          confidence: 86,
          climateRisk: 'Moderate',
          expectedRevenue: 62000,
        ),
      ];

  SeedVarietyOption get _recommendedVariety => _varieties[1];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Variety Advisor',
                subtitle: 'Compare top seed varieties with expected yield, profit, and risk scores.',
              ),
              const SizedBox(height: 18),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RecommendationBadge(text: 'Recommended', color: Color(0xFF1B5E20)),
                    const SizedBox(height: 14),
                    Text(
                      _recommendedVariety.varietyName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'This variety offers the best balance between profit and climate resilience for your farm profile.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildMiniMetric('Yield', '${_recommendedVariety.expectedYield} t/ha', Colors.green),
                        _buildMiniMetric('Profit', '₹${_recommendedVariety.expectedProfit}', Colors.blue),
                        _buildMiniMetric('Climate Risk', '${_recommendedVariety.riskScore}%', Colors.orange),
                        _buildMiniMetric('Confidence', '92%', Colors.teal),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Variety Comparison',
                subtitle: 'A side-by-side view of the top seed options for your farm.',
              ),
              const SizedBox(height: 14),
              Column(
                children: _varieties.map((variety) => _buildVarietyCard(context, variety)).toList(),
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Why this variety is recommended',
                subtitle: 'AI selects the best seed based on yield, weather and profit potential.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBullet('Balanced heat and moisture tolerance.'),
                    _buildBullet('Optimized for stable profit across seasons.'),
                    _buildBullet('Lowest climate risk relative to alternatives.'),
                    _buildBullet('Strong soil compatibility for local districts.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/seed-variety-advisor'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: const Text('Open Full Seed Variety Advisor'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha((0.12 * 255).round()),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color.darken())),
        ],
      ),
    );
  }

  Widget _buildVarietyCard(BuildContext context, SeedVarietyOption variety) {
    final isRecommended = variety.varietyName == _recommendedVariety.varietyName;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isRecommended
            ? const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF26A69A)])
            : const LinearGradient(colors: [Color(0xFFF6F6F6), Color(0xFFFFFFFF)]),
        border: Border.all(color: isRecommended ? const Color(0xFF1B5E20) : Colors.transparent, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    variety.varietyName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isRecommended ? Colors.white : Colors.black,
                        ),
                  ),
                ),
                if (isRecommended)
                  const RecommendationBadge(text: 'Best choice', color: Color(0xFF1B5E20)),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _infoChip(label: 'Duration', value: '${variety.durationDays}d', highlight: isRecommended),
                _infoChip(label: 'Yield', value: '${variety.expectedYield} t/ha', highlight: isRecommended),
                _infoChip(label: 'Profit', value: '₹${variety.expectedProfit}', highlight: isRecommended),
                _infoChip(label: 'Risk', value: '${variety.riskScore}%', highlight: isRecommended),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Confidence', style: TextStyle(color: isRecommended ? Colors.white70 : Colors.black54)),
                Text('${variety.score.toStringAsFixed(0)}%', style: TextStyle(fontWeight: FontWeight.w800, color: isRecommended ? Colors.white : Colors.black)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip({required String label, required String value, required bool highlight}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? Colors.white.withAlpha((0.18 * 255).round()) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: highlight ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 20)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

extension _ColorUtils on Color {
  Color darken([double amount = 0.15]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}
