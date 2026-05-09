import '../models/buyer_match.dart';

class BuyerMatchService {
  Future<List<BuyerMatch>> findBuyerMatches({
    required String crop,
    required String location,
    required double quantityKg,
    required double negotiatedPricePerKg,
  }) async {
    // For demo, return hardcoded buyers
    final buyers = [
      BuyerMatch(
        id: '1',
        buyerName: 'AgriSeva Direct',
        buyerType: 'direct buyer',
        location: location,
        cropNeeded: crop,
        quantityNeededKg: quantityKg * 1.2,
        offeredPricePerKg: negotiatedPricePerKg,
        reliabilityScore: 96,
        distanceKm: 5.0,
        canMatchNegotiatedPrice: true,
        matchScore: 95,
        isDemoData: true,
      ),
      BuyerMatch(
        id: '2',
        buyerName: 'Mandi Direct',
        buyerType: 'mandi',
        location: location,
        cropNeeded: crop,
        quantityNeededKg: quantityKg * 0.8,
        offeredPricePerKg: negotiatedPricePerKg * 0.98,
        reliabilityScore: 91,
        distanceKm: 10.0,
        canMatchNegotiatedPrice: negotiatedPricePerKg * 0.98 >= negotiatedPricePerKg * 0.95,
        matchScore: 88,
        isDemoData: true,
      ),
      BuyerMatch(
        id: '3',
        buyerName: 'Local Wholesale Buyer',
        buyerType: 'wholesaler',
        location: location,
        cropNeeded: crop,
        quantityNeededKg: quantityKg * 0.5,
        offeredPricePerKg: negotiatedPricePerKg * 0.95,
        reliabilityScore: 86,
        distanceKm: 15.0,
        canMatchNegotiatedPrice: negotiatedPricePerKg * 0.95 >= negotiatedPricePerKg * 0.95,
        matchScore: 82,
        isDemoData: true,
      ),
      BuyerMatch(
        id: '4',
        buyerName: 'Community Kitchen NGO',
        buyerType: 'NGO',
        location: location,
        cropNeeded: crop,
        quantityNeededKg: quantityKg * 0.3,
        offeredPricePerKg: 0.0, // For community impact
        reliabilityScore: 78,
        distanceKm: 20.0,
        canMatchNegotiatedPrice: false,
        matchScore: 75,
        isDemoData: true,
      ),
    ];

    // Sort by match score descending
    buyers.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return buyers;
  }
}
