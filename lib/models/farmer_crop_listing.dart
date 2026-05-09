import 'dart:convert';

class FarmerCropListing {
  final String id;
  final String farmerName;
  final String crop;
  final double quantityKg;
  final String location;
  final double expectedPricePerKg;
  final String qualityGrade;
  final DateTime? harvestDate;
  final bool needsTransport;
  final String status; // 'open', 'negotiated', 'sell_request_created', 'sold'
  final DateTime createdAt;

  FarmerCropListing({
    required this.id,
    required this.farmerName,
    required this.crop,
    required this.quantityKg,
    required this.location,
    required this.expectedPricePerKg,
    required this.qualityGrade,
    this.harvestDate,
    required this.needsTransport,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmerName': farmerName,
      'crop': crop,
      'quantityKg': quantityKg,
      'location': location,
      'expectedPricePerKg': expectedPricePerKg,
      'qualityGrade': qualityGrade,
      'harvestDate': harvestDate?.toIso8601String(),
      'needsTransport': needsTransport,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FarmerCropListing.fromJson(Map<String, dynamic> json) {
    return FarmerCropListing(
      id: json['id'] as String,
      farmerName: json['farmerName'] as String,
      crop: json['crop'] as String,
      quantityKg: (json['quantityKg'] as num).toDouble(),
      location: json['location'] as String,
      expectedPricePerKg: (json['expectedPricePerKg'] as num).toDouble(),
      qualityGrade: json['qualityGrade'] as String,
      harvestDate: json['harvestDate'] != null ? DateTime.parse(json['harvestDate'] as String) : null,
      needsTransport: json['needsTransport'] as bool,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static List<FarmerCropListing> listFromJson(String jsonStr) {
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((e) => FarmerCropListing.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static String listToJson(List<FarmerCropListing> listings) {
    return jsonEncode(listings.map((e) => e.toJson()).toList());
  }
}
