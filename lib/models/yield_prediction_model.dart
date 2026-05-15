class YieldPredictionResult {
  final double predictedYield;
  final String unit;
  final String recommendedCrop;
  final int profitEstimate;

  YieldPredictionResult({
    required this.predictedYield,
    required this.unit,
    required this.recommendedCrop,
    required this.profitEstimate,
  });

  factory YieldPredictionResult.fromJson(Map<String, dynamic> json) {
    return YieldPredictionResult(
      predictedYield: _toDouble(json['predicted_yield']),
      unit: json['unit']?.toString() ?? 'tons/hectare',
      recommendedCrop: json['recommended_crop']?.toString() ?? 'Rice',
      profitEstimate: _toInt(json['profit_estimate']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.round() ?? 0;
    }
    return 0;
  }
}
