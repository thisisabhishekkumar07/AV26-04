import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/seed_variety_model.dart';
import '../models/soil_data_model.dart';
import '../services/weather_service.dart';

class SeedVarietyService {
  static const String baseUrl = kIsWeb ? 'http://127.0.0.1:3000/api' : 'http://10.0.2.2:3000/api';

  static Future<SeedVarietyRecommendation> getRecommendation({
    required String crop,
    required SoilData soil,
    required WeatherData weather,
    required double predictedYield,
    required String waterAvailability,
    required String riskTolerance,
    required double marketPrice,
    double? seedCost,
    required String irrigationType,
    double? areaHa,
    List<String>? varietyNames,
  }) async {
    final url = Uri.parse('$baseUrl/seed-variety/recommend');
    try {
      final body = jsonEncode({
        'crop': crop,
        'soil': soil.toJson(),
        'weather': {
          'temperature': weather.temperature,
          'humidity': weather.humidity,
          'rainfall': weather.rainfall,
          'forecastRainfall': weather.forecastRainfall,
          'rainyDays': weather.rainyDays,
          'monsoonRisk': weather.monsoonRisk,
          'droughtRisk': weather.droughtRisk,
          'location': weather.locationName,
        },
        'predicted_yield': predictedYield,
        'water_availability': waterAvailability,
        'risk_tolerance': riskTolerance,
        'market_price': marketPrice,
        'seed_cost': seedCost ?? 0.0,
        'irrigation_type': irrigationType,
        'area_ha': areaHa ?? 1.0,
        'variety_names': varietyNames ?? ['110-Day Variety', '130-Day Variety', '150-Day Variety'],
      });
      final response = await http.post(url, headers: {'Content-Type': 'application/json'}, body: body).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SeedVarietyRecommendation.fromJson(data as Map<String, dynamic>);
      }
      throw Exception('Failed to get recommendation: ${response.statusCode}');
    } catch (_) {
      return _demoRecommendation(
        crop: crop,
        soil: soil,
        weather: weather,
        predictedYield: predictedYield,
        marketPrice: marketPrice,
        seedCost: seedCost ?? 18.0,
        irrigationType: irrigationType,
        areaHa: areaHa ?? 1.0,
        varietyNames: varietyNames,
      );
    }
  }

  static SeedVarietyRecommendation _demoRecommendation({
    required String crop,
    required SoilData soil,
    required WeatherData weather,
    required double predictedYield,
    required double marketPrice,
    required double seedCost,
    required String irrigationType,
    required double areaHa,
    List<String>? varietyNames,
  }) {
    final names = varietyNames ?? ['110-Day Variety', '130-Day Variety', '150-Day Variety'];
    final pricePerKg = marketPrice > 1000 ? marketPrice / 100.0 : marketPrice;
    final baseRevenue = predictedYield * 1000 * pricePerKg;
    final baseProfit = max(45000.0, baseRevenue * 0.34 - seedCost * areaHa);

    final options = [
      SeedVarietyOption(
        varietyName: names[0],
        durationDays: 110,
        expectedYield: predictedYield * 0.9,
        expectedProfit: max(38000, baseProfit * 0.88),
        expectedRevenue: baseRevenue * 0.92,
        riskScore: 24.0,
        weatherSuitabilityScore: 78.0,
        soilSuitabilityScore: 80.0,
        climateSuitabilityScore: 76.0,
        diseaseResistanceScore: 72.0,
        confidence: 88.0,
        waterRequirement: 'Medium',
        climateRisk: 'Moderate',
        score: 78.0,
        reasoning: [
          'Quick maturity fits the early monsoon window.',
          'Lower irrigation demand for smaller fields.',
        ],
      ),
      SeedVarietyOption(
        varietyName: names[1],
        durationDays: 130,
        expectedYield: predictedYield,
        expectedProfit: max(52000, baseProfit),
        expectedRevenue: baseRevenue,
        riskScore: 18.0,
        weatherSuitabilityScore: 88.0,
        soilSuitabilityScore: 86.0,
        climateSuitabilityScore: 84.0,
        diseaseResistanceScore: 82.0,
        confidence: 94.0,
        waterRequirement: 'Medium-High',
        climateRisk: 'Low',
        score: 92.0,
        reasoning: [
          'Balanced growth matches expected rainfall.',
          'Highest projected profit with manageable risk.',
        ],
      ),
      SeedVarietyOption(
        varietyName: names[2],
        durationDays: 150,
        expectedYield: predictedYield * 1.05,
        expectedProfit: max(47000, baseProfit * 0.92),
        expectedRevenue: baseRevenue * 1.06,
        riskScore: 28.0,
        weatherSuitabilityScore: 74.0,
        soilSuitabilityScore: 80.0,
        climateSuitabilityScore: 76.0,
        diseaseResistanceScore: 79.0,
        confidence: 86.0,
        waterRequirement: 'High',
        climateRisk: 'Moderate',
        score: 86.0,
        reasoning: [
          'Stronger yield when rainfall is consistent.',
          'Suitable when irrigation is abundant.',
        ],
      ),
    ];

    return SeedVarietyRecommendation(
      weather: WeatherIntelligence(
        temperature: weather.temperature,
        humidity: weather.humidity,
        forecastRainfall: weather.forecastRainfall,
        rainyDays: weather.rainyDays,
        monsoonRisk: weather.monsoonRisk,
        droughtRisk: weather.droughtRisk,
        locationName: weather.locationName,
      ),
      recommendedVariety: options[1],
      alternatives: options,
    );
  }
}
