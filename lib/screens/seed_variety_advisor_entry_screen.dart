import 'package:flutter/material.dart';

class SeedVarietyAdvisorEntryScreen extends StatelessWidget {
  const SeedVarietyAdvisorEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌾 Smart Seed Variety Advisor'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.agriculture_rounded, size: 48, color: Color(0xFF6A1B9A)),
                    SizedBox(height: 16),
                    Text(
                      'AI-powered seed variety recommendation',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Get the best seed variety based on your soil profile, weather outlook, and profit potential.',
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'How it works',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _FeatureStep(
              icon: Icons.grass_rounded,
              label: 'Upload soil report',
              description: 'Extract NPK, pH and fertility values quickly.',
            ),
            const SizedBox(height: 12),
            _FeatureStep(
              icon: Icons.cloud_queue,
              label: 'Fetch weather data',
              description: 'Use weather context to choose the best variety.',
            ),
            const SizedBox(height: 12),
            _FeatureStep(
              icon: Icons.insights_rounded,
              label: 'Get AI recommendation',
              description: 'Recommended seed variety optimized for profit and risk.',
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              icon: const Icon(Icons.upload_file_rounded),
              label: const Text('Start with Soil Health Card'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF2E7D32),
              ),
              onPressed: () => Navigator.pushNamed(context, '/soil-upload'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Continue to Advisor After Prediction'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Complete soil upload and yield prediction first to see seed variety recommendation.'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureStep extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;

  const _FeatureStep({
    required this.icon,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEEE8FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: const Color(0xFF6A1B9A), size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
