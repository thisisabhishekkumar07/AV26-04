class VirtualSoilData {
  final bool success;
  final String source;
  final double confidence;
  final SoilCard soilCard;
  final List<NutrientRecommendation> recommendations;
  final VirtualSoilMetadata? metadata;

  VirtualSoilData({
    required this.success,
    required this.source,
    required this.confidence,
    required this.soilCard,
    required this.recommendations,
    this.metadata,
  });

  factory VirtualSoilData.fromJson(Map<String, dynamic> json) {
    return VirtualSoilData(
      success: json['success'] ?? false,
      source: json['source'] ?? 'unknown',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      soilCard: SoilCard.fromJson(json['soil_card'] ?? {}),
      recommendations: (json['recommendations'] as List<dynamic>?)
          ?.map((e) => NutrientRecommendation.fromJson(e))
          .toList() ?? [],
      metadata: json['metadata'] != null
          ? VirtualSoilMetadata.fromJson(json['metadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'source': source,
      'confidence': confidence,
      'soil_card': soilCard.toJson(),
      'recommendations': recommendations.map((e) => e.toJson()).toList(),
      'metadata': metadata?.toJson(),
    };
  }
}

class SoilCard {
  final double n; // Nitrogen
  final double p; // Phosphorus
  final double k; // Potassium
  final double ph; // pH
  final double organicCarbon; // Organic Carbon
  final double cec; // Cation Exchange Capacity

  SoilCard({
    required this.n,
    required this.p,
    required this.k,
    required this.ph,
    required this.organicCarbon,
    required this.cec,
  });

  factory SoilCard.fromJson(Map<String, dynamic> json) {
    return SoilCard(
      n: (json['N'] ?? 0.0).toDouble(),
      p: (json['P'] ?? 0.0).toDouble(),
      k: (json['K'] ?? 0.0).toDouble(),
      ph: (json['pH'] ?? 7.0).toDouble(),
      organicCarbon: (json['organic_carbon'] ?? 0.0).toDouble(),
      cec: (json['cec'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'N': n,
      'P': p,
      'K': k,
      'pH': ph,
      'organic_carbon': organicCarbon,
      'cec': cec,
    };
  }
}

class NutrientRecommendation {
  final String nutrient;
  final String status;
  final String action;

  NutrientRecommendation({
    required this.nutrient,
    required this.status,
    required this.action,
  });

  factory NutrientRecommendation.fromJson(Map<String, dynamic> json) {
    return NutrientRecommendation(
      nutrient: json['nutrient'] ?? '',
      status: json['status'] ?? '',
      action: json['action'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nutrient': nutrient,
      'status': status,
      'action': action,
    };
  }
}

class VirtualSoilMetadata {
  final double latitude;
  final double longitude;
  final String district;
  final int? apiSuccessCount;
  final String? note;

  VirtualSoilMetadata({
    required this.latitude,
    required this.longitude,
    required this.district,
    this.apiSuccessCount,
    this.note,
  });

  factory VirtualSoilMetadata.fromJson(Map<String, dynamic> json) {
    return VirtualSoilMetadata(
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      district: json['district'] ?? '',
      apiSuccessCount: json['api_success_count'],
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'district': district,
      'api_success_count': apiSuccessCount,
      'note': note,
    };
  }
}