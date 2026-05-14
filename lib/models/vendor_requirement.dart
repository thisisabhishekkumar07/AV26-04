class VendorRequirement {
  final String vendorId;
  final String vendorName;
  final String vendorPhone;
  final String crop;
  final String location;
  final int quantityNeeded;
  final double offeredPricePerKg;
  final double reliabilityScore;
  final double rating;
  final String buyerType;
  double matchScore;

  VendorRequirement({
    required this.vendorId,
    required this.vendorName,
    required this.vendorPhone,
    required this.crop,
    required this.location,
    required this.quantityNeeded,
    required this.offeredPricePerKg,
    required this.reliabilityScore,
    required this.rating,
    required this.buyerType,
    this.matchScore = 0.0,
  });

  factory VendorRequirement.fromMap(Map<String, dynamic> map) {
    return VendorRequirement(
      vendorId: map['vendorId'] ?? '',
      vendorName: map['vendorName'] ?? '',
      vendorPhone: map['vendorPhone'] ?? '',
      crop: map['crop'] ?? '',
      location: map['location'] ?? '',
      quantityNeeded: map['quantityNeeded'] ?? 0,
      offeredPricePerKg: map['offeredPricePerKg'] ?? 0.0,
      reliabilityScore: map['reliabilityScore'] ?? 0.0,
      rating: map['rating'] ?? 0.0,
      buyerType: map['buyerType'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vendorId': vendorId,
      'vendorName': vendorName,
      'vendorPhone': vendorPhone,
      'crop': crop,
      'location': location,
      'quantityNeeded': quantityNeeded,
      'offeredPricePerKg': offeredPricePerKg,
      'reliabilityScore': reliabilityScore,
      'rating': rating,
      'buyerType': buyerType,
    };
  }
}