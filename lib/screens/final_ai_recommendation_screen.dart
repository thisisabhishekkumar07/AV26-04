import 'package:flutter/material.dart';
import '../models/seed_variety_model.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/recommendation_badge.dart';
import '../widgets/glass_card.dart';
import '../widgets/line_chart_card.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/risk_badge.dart';

class FinalAIRecommendationScreen extends StatelessWidget {
  const FinalAIRecommendationScreen({super.key});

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
          reasoning: [],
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
          reasoning: [],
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
          reasoning: [],
          waterRequirement: 'High',
          diseaseResistanceScore: 79,
          climateSuitabilityScore: 76,
          confidence: 86,
          climateRisk: 'Moderate',
          expectedRevenue: 62000,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recommended = _varieties[1];
    final profitValues = _varieties.map((option) => option.expectedProfit.toDouble()).toList();
    final riskValues = _varieties.map((option) => option.riskScore.toDouble()).toList();
    final scoreValues = _varieties.map((option) => option.score.toDouble()).toList();
    final labels = _varieties.map((option) => option.varietyName).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeroBanner(
                title: 'Best Variety Recommended by AgriSense AI',
                subtitle: 'A final decision layer that combines soil, weather, yield and variety intelligence.',
              ),
              const SizedBox(height: 22),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const RecommendationBadge(text: 'Final AI Recommendation', color: Color(0xFF1B5E20)),
                      const SizedBox(height: 18),
                      Text(recommended.varietyName, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Text('Expected yield and profitability are optimized for the current farm profile.', style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 20),
                      Wrap(spacing: 12, runSpacing: 12, children: [
                        RiskBadge(label: 'Yield', value: '${recommended.expectedYield.toStringAsFixed(1)} t/ha', color: const Color(0xFF1B5E20)),
                        RiskBadge(label: 'Profit', value: '₹${recommended.expectedProfit}', color: const Color(0xFF0288D1)),
                        RiskBadge(label: 'Risk', value: '${recommended.riskScore}%', color: const Color(0xFFFB8C00)),
                        RiskBadge(label: 'Confidence', value: '${recommended.confidence}%', color: const Color(0xFF2E7D32)),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Reasoning', subtitle: 'Why the AI selected this variety.'),
              const SizedBox(height: 14),
              const GlassCard(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReasonPoint(text: 'Soil fertility supports medium-duration crop performance.'),
                      _ReasonPoint(text: 'Weather outlook is favorable for stable rains.'),
                      _ReasonPoint(text: 'Historical yield patterns favor this variety.'),
                      _ReasonPoint(text: 'Profit exceeds alternatives while keeping risk moderate.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              LineChartCard(title: 'AI Suitability Score', values: scoreValues, labels: labels, color: const Color(0xFF6A1B9A)),
              const SizedBox(height: 18),
              LineChartCard(title: 'Projected Profit', values: profitValues, labels: labels, color: const Color(0xFF1B5E20)),
              const SizedBox(height: 18),
              BarChartCard(title: 'Risk Comparison', values: riskValues, labels: labels, color: const Color(0xFFFB8C00)),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Variety Comparison', subtitle: 'How the top choices stack up.'),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: theme.colorScheme.surface),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFF1B5E20)),
                    headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    dataRowColor: WidgetStateProperty.resolveWith((states) => Colors.grey.withAlpha(20)),
                    columns: const [
                      DataColumn(label: Text('Variety')),
                      DataColumn(label: Text('Yield')),
                      DataColumn(label: Text('Profit')),
                      DataColumn(label: Text('Risk')),
                      DataColumn(label: Text('Score')),
                    ],
                    rows: _varieties.map((option) {
                      final highlight = option.varietyName == recommended.varietyName;
                      return DataRow(
                        color: WidgetStateProperty.all(highlight ? const Color(0xFFE8F5E9) : Colors.transparent),
                        cells: [
                          DataCell(Text(option.varietyName, style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text('${option.expectedYield} t/ha', style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text('₹${option.expectedProfit}', style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text('${option.riskScore}%', style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text('${option.score.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w600))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                child: const Text('Export Recommendation Report'),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/smart-crop-calendar', arguments: {
                  'cropName': 'Tomato',
                  'variety': recommended,
                  'predictedYield': recommended.expectedYield,
                  'expectedProfit': recommended.expectedProfit,
                  'maturityDays': recommended.durationDays,
                }),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                child: const Text('View Smart Crop Calendar'),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/supply-chain', arguments: {
                  'cropName': 'Tomato',
                  'predictedYield': recommended.expectedYield,
                  'harvestDate': DateTime.now().add(Duration(days: recommended.durationDays)),
                  'location': 'Bengaluru Rural',
                  'estimatedValue': recommended.expectedRevenue.toDouble(),
                  'profitEstimate': recommended.expectedProfit.toDouble(),
                }),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                child: const Text('Find Storage & Transport'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonPoint extends StatelessWidget {
  final String text;

  const _ReasonPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 20)),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
