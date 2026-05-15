import 'dart:convert';
import 'package:http/http.dart' as http;

class DailyForecast {
  final DateTime date;
  final double dayTemp;
  final double nightTemp;
  final double rain;
  final int humidity;

  DailyForecast({
    required this.date,
    required this.dayTemp,
    required this.nightTemp,
    required this.rain,
    required this.humidity,
  });
}

class WeatherData {
  final double temperature;
  final int humidity;
  final double rainfall;
  final double forecastRainfall;
  final int rainyDays;
  final String monsoonRisk;
  final String droughtRisk;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final List<DailyForecast> dailyForecasts;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.forecastRainfall,
    required this.rainyDays,
    required this.monsoonRisk,
    required this.droughtRisk,
    required this.locationName,
    this.latitude,
    this.longitude,
    this.dailyForecasts = const [],
  });
}

class WeatherService {
  static const String openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '983741c8bd8a8570944daaa89b9e7f3a',
  );

  static Future<WeatherData> fetchWeather({
    String city = 'Varanasi',
    double? latitude,
    double? longitude,
  }) async {
    try {
      if (openWeatherApiKey.isEmpty) {
        throw Exception('Missing OpenWeather API Key');
      }

      final currentUri = (latitude != null && longitude != null)
          ? Uri.parse(
              'https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&units=metric&appid=$openWeatherApiKey',
            )
          : Uri.parse(
              'https://api.openweathermap.org/data/2.5/weather?q=$city&units=metric&appid=$openWeatherApiKey',
            );

      final response = await http.get(currentUri, headers: {'Accept': 'application/json'}).timeout(
            const Duration(seconds: 20),
          );

      if (response.statusCode != 200) {
        throw Exception('Weather API failed: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final main = decoded['main'] as Map<String, dynamic>? ?? {};
      final currentRain = _toDouble((decoded['rain'] as Map<String, dynamic>?)?['1h'] ?? (decoded['rain'] as Map<String, dynamic>?)?['3h'] ?? 0);
      final locationName = decoded['name'] as String? ?? city;
      final lat = latitude ?? (decoded['coord']?['lat'] as num?)?.toDouble();
      final lon = longitude ?? (decoded['coord']?['lon'] as num?)?.toDouble();

      final forecast = (lat != null && lon != null)
          ? await _fetchForecastData(lat, lon)
          : null;

      return WeatherData(
        temperature: _toDouble(main['temp']),
        humidity: _toInt(main['humidity']),
        rainfall: currentRain,
        forecastRainfall: forecast?['forecastRainfall'] ?? 0.0,
        rainyDays: forecast?['rainyDays'] ?? 0,
        monsoonRisk: forecast?['monsoonRisk'] ?? 'Unknown',
        droughtRisk: forecast?['droughtRisk'] ?? 'Unknown',
        locationName: locationName,
        latitude: lat,
        longitude: lon,
        dailyForecasts: forecast?['dailyForecasts'] ?? <DailyForecast>[],
      );
    } catch (e) {
      return WeatherData(
        temperature: 28.0,
        humidity: 60,
        rainfall: 0.0,
        forecastRainfall: 120.0,
        rainyDays: 5,
        monsoonRisk: 'Medium',
        droughtRisk: 'Low',
        locationName: city,
        latitude: latitude,
        longitude: longitude,
        dailyForecasts: [],
      );
    }
  }

  static Future<Map<String, dynamic>> _fetchForecastData(double lat, double lon) async {
    try {
      final forecastUri = Uri.parse(
        'https://api.openweathermap.org/data/3.0/onecall?lat=$lat&lon=$lon&exclude=minutely,alerts&units=metric&appid=$openWeatherApiKey',
      );
      final response = await http.get(forecastUri, headers: {'Accept': 'application/json'}).timeout(
            const Duration(seconds: 20),
          );

      if (response.statusCode != 200) {
        throw Exception('Forecast API failed: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final daily = (decoded['daily'] as List<dynamic>?) ?? [];

      double totalForecastRain = 0.0;
      int rainyDays = 0;
      double avgTemp = 0.0;
      int count = 0;
      final List<DailyForecast> dailyForecasts = [];

      for (final item in daily.take(10)) {
        final day = item as Map<String, dynamic>;
        final rain = _toDouble(day['rain'] ?? 0);
        totalForecastRain += rain;
        if (rain > 2.0) rainyDays += 1;

        final temp = day['temp'] as Map<String, dynamic>?;
        if (temp != null) {
          final dayTemp = _toDouble(temp['day']);
          final nightTemp = _toDouble(temp['night']);
          if (dayTemp > 0 || nightTemp > 0) {
            avgTemp += (dayTemp + nightTemp) / 2.0;
            count += 1;
          }
          final humidity = _toInt(day['humidity'] ?? 60);
          final timestamp = day['dt'] as int?;
          final date = timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp * 1000) : DateTime.now();

          dailyForecasts.add(DailyForecast(
            date: date,
            dayTemp: dayTemp,
            nightTemp: nightTemp,
            rain: rain,
            humidity: humidity,
          ));
        }
      }

      final averageTemp = count > 0 ? avgTemp / count : 0.0;
      final monsoonRisk = _computeMonsoonRisk(totalForecastRain, rainyDays, averageTemp);
      final droughtRisk = _computeDroughtRisk(totalForecastRain, averageTemp);

      return {
        'forecastRainfall': totalForecastRain,
        'rainyDays': rainyDays,
        'monsoonRisk': monsoonRisk,
        'droughtRisk': droughtRisk,
        'dailyForecasts': dailyForecasts,
      };
    } catch (e) {
      return {
        'forecastRainfall': 120.0,
        'rainyDays': 5,
        'monsoonRisk': 'Medium',
        'droughtRisk': 'Low',
        'dailyForecasts': <DailyForecast>[],
      };
    }
  }

  static String _computeMonsoonRisk(double forecastRain, int rainyDays, double avgTemp) {
    if (forecastRain >= 140 || rainyDays >= 6) {
      return 'High';
    } else if (forecastRain >= 70 || rainyDays >= 3) {
      return 'Medium';
    }
    return 'Low';
  }

  static String _computeDroughtRisk(double forecastRain, double avgTemp) {
    if (forecastRain < 25.0 && avgTemp >= 34.0) {
      return 'High';
    } else if (forecastRain < 45.0 && avgTemp >= 32.0) {
      return 'Medium';
    }
    return 'Low';
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
