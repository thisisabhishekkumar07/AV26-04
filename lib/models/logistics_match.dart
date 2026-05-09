class LogisticsMatch {
  final String id;
  final String name;
  final String roleType; // farmer / buyer
  final String location;
  final String crop;
  final double quantityKg;
  final String requirementText;
  final int score;
  final String ratingLabel;
  final String matchReason;
  final bool isDemoData;
  final String? phone;
  final double? distanceKm;
  final double? estimatedFare;
  final DateTime? createdAt;

  LogisticsMatch({
    required this.id,
    required this.name,
    required this.roleType,
    required this.location,
    required this.crop,
    required this.quantityKg,
    required this.requirementText,
    required this.score,
    required this.ratingLabel,
    required this.matchReason,
    required this.isDemoData,
    this.phone,
    this.distanceKm,
    this.estimatedFare,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'roleType': roleType,
      'location': location,
      'crop': crop,
      'quantityKg': quantityKg,
      'requirementText': requirementText,
      'score': score,
      'ratingLabel': ratingLabel,
      'matchReason': matchReason,
      'isDemoData': isDemoData,
      'phone': phone,
      'distanceKm': distanceKm,
      'estimatedFare': estimatedFare,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory LogisticsMatch.fromJson(Map<String, dynamic> json) {
    return LogisticsMatch(
      id: json['id'] as String,
      name: json['name'] as String,
      roleType: json['roleType'] as String,
      location: json['location'] as String,
      crop: json['crop'] as String,
      quantityKg: (json['quantityKg'] as num).toDouble(),
      requirementText: json['requirementText'] as String,
      score: (json['score'] as num).toInt(),
      ratingLabel: json['ratingLabel'] as String,
      matchReason: json['matchReason'] as String,
      isDemoData: json['isDemoData'] as bool,
      phone: json['phone'] as String?,
      distanceKm: json['distanceKm'] != null ? (json['distanceKm'] as num).toDouble() : null,
      estimatedFare: json['estimatedFare'] != null ? (json['estimatedFare'] as num).toDouble() : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
    );
  }
}
