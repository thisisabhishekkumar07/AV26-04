import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/soil_data_model.dart';
import '../models/yield_prediction_model.dart';
import 'weather_service.dart';

class YieldPredictionService {
  static const String baseUrl = 'http://10.0.2.2:3000';

  /// Change to http://localhost:3000 on iOS simulator or desktop.
  static Future<YieldPredictionResult> predictYield({
    required SoilData soilData,
    required WeatherData weatherData,
  }) async {
    final uri = Uri.parse('$baseUrl/api/yield/predict');
    final payload = {
      'N': soilData.n,
      'P': soilData.p,
      'K': soilData.k,
      'ph': soilData.ph,
      'rainfall': weatherData.rainfall,
      'temperature': weatherData.temperature,
      'humidity': weatherData.humidity,
    };

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw Exception('Prediction failed: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic> && decoded['success'] == true) {
      return YieldPredictionResult.fromJson(decoded);
    }

    if (decoded is Map<String, dynamic>) {
      return YieldPredictionResult.fromJson(decoded);
    }

    throw Exception('Unexpected prediction response.');
  }
}
