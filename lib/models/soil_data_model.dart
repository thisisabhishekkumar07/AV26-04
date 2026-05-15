class SoilData {
  final int n;
  final int p;
  final int k;
  final double ph;
  final double organicCarbon;

  SoilData({
    required this.n,
    required this.p,
    required this.k,
    required this.ph,
    required this.organicCarbon,
  });

  factory SoilData.fromJson(Map<String, dynamic> json) {
    return SoilData(
      n: _toInt(json['N']),
      p: _toInt(json['P']),
      k: _toInt(json['K']),
      ph: _toDouble(json['ph']),
      organicCarbon: _toDouble(json['organic_carbon'] ?? json['organicCarbon']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'N': n,
      'P': p,
      'K': k,
      'ph': ph,
      'organic_carbon': organicCarbon,
    };
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
    }
    return 0;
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
}
