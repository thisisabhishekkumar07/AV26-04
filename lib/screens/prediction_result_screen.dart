import 'package:flutter/material.dart';
import '../models/soil_data_model.dart';
import '../models/yield_prediction_model.dart';
import '../services/weather_service.dart';
import 'seed_variety_advisor_screen.dart';

class PredictionResultScreen extends StatelessWidget {
  final YieldPredictionResult prediction;
  final SoilData soilData;
  final WeatherData weatherData;

  const PredictionResultScreen({
    required this.prediction,
    required this.soilData,
    required this.weatherData,
    super.key,
  });

  Widget _buildCardItem({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction Result'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Yield Estimate', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Text(
                      '${prediction.predictedYield.toStringAsFixed(2)} ${prediction.unit}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Recommended crop: ${prediction.recommendedCrop}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estimated profit: ₹${prediction.profitEstimate}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SeedVarietyAdvisorScreen(
                    crop: prediction.recommendedCrop,
                    soilData: soilData,
                    weatherData: weatherData,
                    predictedYield: prediction.predictedYield,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('🌾 Optimize Seed Variety'),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Soil Summary', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _buildCardItem(
                      context: context,
                      label: 'Nitrogen (N)',
                      value: '${soilData.n} mg/kg',
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'Phosphorus (P)',
                      value: '${soilData.p} mg/kg',
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'Potassium (K)',
                      value: '${soilData.k} mg/kg',
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'pH',
                      value: soilData.ph.toStringAsFixed(1),
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'Organic Carbon',
                      value: '${soilData.organicCarbon.toStringAsFixed(1)}%',
                    ),
                    const SizedBox(height: 18),
                    Text('Weather Summary', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _buildCardItem(
                      context: context,
                      label: 'Temperature',
                      value: '${weatherData.temperature.toStringAsFixed(1)} °C',
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'Humidity',
                      value: '${weatherData.humidity}%',
                    ),
                    _buildCardItem(
                      context: context,
                      label: 'Rainfall',
                      value: '${weatherData.rainfall.toStringAsFixed(1)} mm',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
