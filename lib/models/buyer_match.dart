class BuyerMatch {
  final String id;
  final String buyerName;
  final String buyerType; // mandi / wholesaler / retailer / NGO / direct buyer
  final String location;
  final String cropNeeded;
  final double quantityNeededKg;
  final double offeredPricePerKg;
  final int reliabilityScore;
  final double distanceKm;
  final bool canMatchNegotiatedPrice;
  final int matchScore;
  final bool isDemoData;

  BuyerMatch({
    required this.id,
    required this.buyerName,
    required this.buyerType,
    required this.location,
    required this.cropNeeded,
    required this.quantityNeededKg,
    required this.offeredPricePerKg,
    required this.reliabilityScore,
    required this.distanceKm,
    required this.canMatchNegotiatedPrice,
    required this.matchScore,
    required this.isDemoData,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyerName': buyerName,
      'buyerType': buyerType,
      'location': location,
      'cropNeeded': cropNeeded,
      'quantityNeededKg': quantityNeededKg,
      'offeredPricePerKg': offeredPricePerKg,
      'reliabilityScore': reliabilityScore,
      'distanceKm': distanceKm,
      'canMatchNegotiatedPrice': canMatchNegotiatedPrice,
      'matchScore': matchScore,
      'isDemoData': isDemoData,
    };
  }

  factory BuyerMatch.fromJson(Map<String, dynamic> json) {
    return BuyerMatch(
      id: json['id'],
      buyerName: json['buyerName'],
      buyerType: json['buyerType'],
      location: json['location'],
      cropNeeded: json['cropNeeded'],
      quantityNeededKg: json['quantityNeededKg'],
      offeredPricePerKg: json['offeredPricePerKg'],
      reliabilityScore: json['reliabilityScore'],
      distanceKm: json['distanceKm'],
      canMatchNegotiatedPrice: json['canMatchNegotiatedPrice'],
      matchScore: json['matchScore'],
      isDemoData: json['isDemoData'],
    );
  }
}
