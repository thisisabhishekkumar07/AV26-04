class SellRequest {
  final String id;
  final String farmerId;
  final String farmerName;
  final String farmerPhone;
  final String vendorId;
  final String vendorName;
  final String vendorPhone;
  final String cropListingId;
  final String cropName;
  final int quantity;
  final double requestedPrice;
  final double expectedPrice;
  final String qualityGrade;
  final String location;
  final double matchScore;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;

  SellRequest({
    this.id = '',
    required this.farmerId,
    required this.farmerName,
    required this.farmerPhone,
    required this.vendorId,
    required this.vendorName,
    required this.vendorPhone,
    required this.cropListingId,
    required this.cropName,
    required this.quantity,
    required this.requestedPrice,
    required this.expectedPrice,
    required this.qualityGrade,
    required this.location,
    required this.matchScore,
    required this.status,
    required this.createdAt,
    this.approvedAt,
    this.rejectedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'farmerId': farmerId,
      'farmerName': farmerName,
      'farmerPhone': farmerPhone,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'vendorPhone': vendorPhone,
      'cropListingId': cropListingId,
      'cropName': cropName,
      'quantity': quantity,
      'requestedPrice': requestedPrice,
      'expectedPrice': expectedPrice,
      'qualityGrade': qualityGrade,
      'location': location,
      'matchScore': matchScore,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      if (approvedAt != null) 'approvedAt': approvedAt!.toIso8601String(),
      if (rejectedAt != null) 'rejectedAt': rejectedAt!.toIso8601String(),
    };
  }

  factory SellRequest.fromMap(Map<String, dynamic> map) {
    return SellRequest(
      id: map['id'] ?? '',
      farmerId: map['farmerId'] ?? '',
      farmerName: map['farmerName'] ?? '',
      farmerPhone: map['farmerPhone'] ?? '',
      vendorId: map['vendorId'] ?? '',
      vendorName: map['vendorName'] ?? '',
      vendorPhone: map['vendorPhone'] ?? '',
      cropListingId: map['cropListingId'] ?? '',
      cropName: map['cropName'] ?? '',
      quantity: map['quantity'] ?? 0,
      requestedPrice: map['requestedPrice'] ?? 0.0,
      expectedPrice: map['expectedPrice'] ?? 0.0,
      qualityGrade: map['qualityGrade'] ?? '',
      location: map['location'] ?? '',
      matchScore: map['matchScore'] ?? 0.0,
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      approvedAt: map['approvedAt'] != null ? DateTime.parse(map['approvedAt']) : null,
      rejectedAt: map['rejectedAt'] != null ? DateTime.parse(map['rejectedAt']) : null,
    );
  }
}