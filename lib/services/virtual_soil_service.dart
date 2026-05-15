import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/virtual_soil_model.dart';

class VirtualSoilService {
  static final String baseUrl = kIsWeb ? 'http://127.0.0.1:3000' : 'http://10.0.2.2:3000';

  /// Generate virtual soil health card using GPS and district data
  static Future<VirtualSoilData> generateVirtualSoilCard({
    required double latitude,
    required double longitude,
    required String state,
    required String district,
    String? lastCrop,
    String? irrigationType,
  }) async {
    final uri = Uri.parse('$baseUrl/api/virtual-soil/generate');

    final requestBody = {
      'lat': latitude,
      'lon': longitude,
      'state': state,
      'district': district,
      'last_crop': lastCrop ?? 'Unknown',
      'irrigation': irrigationType ?? 'Unknown',
    };

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw Exception('Request timed out. Please try again.'),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return VirtualSoilData.fromJson(decoded);
        } else {
          throw Exception('Invalid response format from server.');
        }
      } else {
        throw Exception(
          'Server error: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      // Return fallback data if API fails
      return _getFallbackSoilData(latitude, longitude, district);
    }
  }

  /// Fallback soil data when API is unavailable
  static VirtualSoilData _getFallbackSoilData(
    double latitude,
    double longitude,
    String district,
  ) {
    return VirtualSoilData(
      success: true,
      source: 'fallback',
      confidence: 0.60,
      soilCard: SoilCard(
        n: 0.65,
        p: 22.5,
        k: 180.0,
        ph: 6.8,
        organicCarbon: 0.75,
        cec: 18.2,
      ),
      recommendations: [
        NutrientRecommendation(
          nutrient: 'Nitrogen',
          status: 'Medium',
          action: 'Apply Urea @ 60-80 kg/ha',
        ),
        NutrientRecommendation(
          nutrient: 'Phosphorus',
          status: 'Medium',
          action: 'Apply Single Super Phosphate @ 150-200 kg/ha',
        ),
        NutrientRecommendation(
          nutrient: 'Potassium',
          status: 'Medium',
          action: 'Apply Muriate of Potash @ 75-100 kg/ha',
        ),
        NutrientRecommendation(
          nutrient: 'pH',
          status: 'Optimal',
          action: 'No pH correction needed',
        ),
        NutrientRecommendation(
          nutrient: 'Organic Carbon',
          status: 'Medium',
          action: 'Apply Farm Yard Manure @ 5-10 tonnes/ha',
        ),
      ],
      metadata: VirtualSoilMetadata(
        latitude: latitude,
        longitude: longitude,
        district: district,
        note: 'Using offline fallback data',
      ),
    );
  }
}