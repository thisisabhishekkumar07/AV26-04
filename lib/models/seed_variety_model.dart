class WeatherIntelligence {
  final double temperature;
  final int humidity;
  final double forecastRainfall;
  final int rainyDays;
  final String monsoonRisk;
  final String droughtRisk;
  final String locationName;

  WeatherIntelligence({
    required this.temperature,
    required this.humidity,
    required this.forecastRainfall,
    required this.rainyDays,
    required this.monsoonRisk,
    required this.droughtRisk,
    required this.locationName,
  });

  factory WeatherIntelligence.fromJson(Map<String, dynamic> json) {
    return WeatherIntelligence(
      temperature: _toDouble(json['temperature']),
      humidity: _toInt(json['humidity']),
      forecastRainfall: _toDouble(json['forecastRainfall']),
      rainyDays: _toInt(json['rainyDays']),
      monsoonRisk: json['monsoonRisk'] ?? 'Unknown',
      droughtRisk: json['droughtRisk'] ?? 'Unknown',
      locationName: json['locationName'] ?? json['location'] ?? 'Unknown',
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class SeedVarietyOption {
  final String varietyName;
  final int durationDays;
  final double expectedYield;
  final double expectedProfit;
  final double riskScore;
  final double weatherSuitabilityScore;
  final double soilSuitabilityScore;
  final double score;
  final List<String> reasoning;
  final String waterRequirement;
  final double diseaseResistanceScore;
  final double climateSuitabilityScore;
  final double confidence;
  final String climateRisk;
  final double expectedRevenue;

  SeedVarietyOption({
    required this.varietyName,
    required this.durationDays,
    required this.expectedYield,
    required this.expectedProfit,
    required this.riskScore,
    required this.weatherSuitabilityScore,
    required this.soilSuitabilityScore,
    required this.score,
    required this.reasoning,
    this.waterRequirement = 'Medium',
    required this.diseaseResistanceScore,
    required this.climateSuitabilityScore,
    required this.confidence,
    required this.climateRisk,
    required this.expectedRevenue,
  });

  factory SeedVarietyOption.fromJson(Map<String, dynamic> json) {
    return SeedVarietyOption(
      varietyName: json['variety_name'] ?? json['name'] ?? 'Unknown Variety',
      durationDays: _toInt(json['duration_days'] ?? json['durationDays']),
      expectedYield: _toDouble(json['expected_yield'] ?? json['expectedYield']),
      expectedProfit: _toDouble(json['expected_profit'] ?? json['expectedProfit']),
      riskScore: _toDouble(json['risk_score'] ?? json['riskScore']),
      weatherSuitabilityScore: _toDouble(json['weather_suitability_score'] ?? json['weatherSuitabilityScore']),
      soilSuitabilityScore: _toDouble(json['soil_suitability_score'] ?? json['soilSuitabilityScore']),
      score: _toDouble(json['score']),
      reasoning: (json['reasoning'] as List<dynamic>?)?.map((item) => item.toString()).toList() ?? [],
      waterRequirement: json['water_requirement'] ?? json['waterRequirement'] ?? 'Medium',
      diseaseResistanceScore: _toDouble(json['disease_resistance_score'] ?? json['diseaseResistanceScore']),
      climateSuitabilityScore: _toDouble(json['climate_suitability_score'] ?? json['climateSuitabilityScore']),
      confidence: _toDouble(json['confidence']),
      climateRisk: json['climate_risk'] ?? json['climateRisk'] ?? 'Moderate',
      expectedRevenue: _toDouble(json['expected_revenue'] ?? json['expectedRevenue']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class SeedVarietyRecommendation {
  final WeatherIntelligence weather;
  final SeedVarietyOption recommendedVariety;
  final List<SeedVarietyOption> alternatives;

  SeedVarietyRecommendation({
    required this.weather,
    required this.recommendedVariety,
    required this.alternatives,
  });

  factory SeedVarietyRecommendation.fromJson(Map<String, dynamic> json) {
    return SeedVarietyRecommendation(
      weather: WeatherIntelligence.fromJson(json['weather'] as Map<String, dynamic>),
      recommendedVariety: SeedVarietyOption.fromJson(json['recommendedVariety'] as Map<String, dynamic>),
      alternatives: (json['alternatives'] as List<dynamic>)
          .map((alt) => SeedVarietyOption.fromJson(alt as Map<String, dynamic>))
          .toList(),
    );
  }
}
