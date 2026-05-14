class PurchaseRequest {
  final String id;
  final String buyerId;
  final String buyerName;
  final String buyerType;
  final String farmerId;
  final String farmerName;
  final String cropListingId;
  final String crop;
  final num quantityKg;
  final double originalPrice;
  final double negotiatedPrice;
  final double matchScore;
  final String status; // negotiated, confirmed, rejected
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? rejectedAt;

  PurchaseRequest({
    this.id = '',
    required this.buyerId,
    required this.buyerName,
    required this.buyerType,
    required this.farmerId,
    required this.farmerName,
    required this.cropListingId,
    required this.crop,
    required this.quantityKg,
    required this.originalPrice,
    required this.negotiatedPrice,
    required this.matchScore,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
    this.rejectedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'buyerId': buyerId,
      'buyerName': buyerName,
      'buyerType': buyerType,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'cropListingId': cropListingId,
      'crop': crop,
      'quantityKg': quantityKg,
      'originalPrice': originalPrice,
      'negotiatedPrice': negotiatedPrice,
      'matchScore': matchScore,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      if (confirmedAt != null) 'confirmedAt': confirmedAt!.toIso8601String(),
      if (rejectedAt != null) 'rejectedAt': rejectedAt!.toIso8601String(),
    };
  }

  factory PurchaseRequest.fromMap(Map<String, dynamic> map) {
    return PurchaseRequest(
      id: map['id'] ?? '',
      buyerId: map['buyerId'] ?? '',
      buyerName: map['buyerName'] ?? '',
      buyerType: map['buyerType'] ?? 'vendor',
      farmerId: map['farmerId'] ?? '',
      farmerName: map['farmerName'] ?? '',
      cropListingId: map['cropListingId'] ?? '',
      crop: map['crop'] ?? '',
      quantityKg: map['quantityKg'] ?? 0,
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      negotiatedPrice: (map['negotiatedPrice'] ?? 0).toDouble(),
      matchScore: (map['matchScore'] ?? 0).toDouble(),
      status: map['status'] ?? 'negotiated',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      confirmedAt: map['confirmedAt'] != null ? DateTime.parse(map['confirmedAt']) : null,
      rejectedAt: map['rejectedAt'] != null ? DateTime.parse(map['rejectedAt']) : null,
    );
  }

  double get savings => originalPrice - negotiatedPrice;
  double get savingsPercentage => originalPrice > 0 ? (savings / originalPrice) * 100 : 0;
}
