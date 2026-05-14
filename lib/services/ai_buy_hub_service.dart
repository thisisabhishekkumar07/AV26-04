import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/purchase_request.dart';

class AiBuyHubService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all available crops from existing crop listings
  static Future<List<String>> getAvailableCrops() async {
    try {
      final snapshot = await _firestore.collection('crop_listings').get();

      final crops = <String>{};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final crop = data['crop'] as String?;
        if (crop != null && crop.isNotEmpty) {
          crops.add(crop);
        }
      }

      return crops.toList()..sort();
    } catch (e) {
      print('Error getting available crops: $e');
      return [];
    }
  }

  /// Get farmers offering a specific crop
  static Future<List<Map<String, dynamic>>> getFarmersForCrop(String crop) async {
    try {
      final snapshot = await _firestore
          .collection('crop_listings')
          .where('crop', isEqualTo: crop)
          .where('status', isEqualTo: 'available')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting farmers for crop: $e');
      return [];
    }
  }

  /// Find the perfect match using AI scoring
  static Future<Map<String, dynamic>?> findPerfectMatch(
    List<Map<String, dynamic>> farmers,
    String buyerType,
  ) async {
    if (farmers.isEmpty) return null;

    // Calculate match scores for all farmers
    final scoredFarmers = farmers.map((farmer) {
      final score = _calculateMatchScore(farmer, buyerType);
      return {...farmer, 'matchScore': score};
    }).toList();

    // Sort by score descending
    scoredFarmers.sort((a, b) => (b['matchScore'] as double).compareTo(a['matchScore'] as double));

    // Return the best match
    return scoredFarmers.first;
  }

  /// Calculate match score based on multiple factors
  static double _calculateMatchScore(Map<String, dynamic> farmer, String buyerType) {
    double score = 50.0; // Base score

    // Quality grade bonus (A=10, B=5, C=0)
    final quality = farmer['qualityGrade'] as String? ?? 'C';
    switch (quality.toUpperCase()) {
      case 'A':
        score += 10;
        break;
      case 'B':
        score += 5;
        break;
    }

    // Quantity compatibility (prefer larger quantities)
    final quantity = farmer['quantityKg'] as num? ?? 0;
    if (quantity >= 1000) score += 8;
    else if (quantity >= 500) score += 5;
    else if (quantity >= 100) score += 2;

    // Price competitiveness (lower prices get higher scores)
    final price = farmer['expectedPricePerKg'] as num? ?? 0;
    if (price <= 20) score += 8;
    else if (price <= 30) score += 5;
    else if (price <= 50) score += 2;

    // Reliability score (if available)
    final reliability = farmer['reliabilityScore'] as num? ?? 70;
    score += (reliability - 70) / 10; // Convert to +/- points

    // Buyer type priority bonus
    switch (buyerType.toLowerCase()) {
      case 'ngo':
        score += 15; // NGO priority
        break;
      case 'institutional':
        score += 10; // Institutional buyer priority
        break;
      case 'vendor':
        score += 0; // Standard vendor
        break;
    }

    // Distance factor (closer = higher score)
    // For now, assume all are within reasonable distance
    score += 5;

    return score.clamp(0, 100);
  }

  /// Negotiate the best price using AI
  static Future<Map<String, dynamic>> negotiatePrice(
    Map<String, dynamic> farmer,
    String buyerType,
  ) async {
    final originalPrice = farmer['expectedPricePerKg'] as num? ?? 0.0;
    double negotiatedPrice = originalPrice.toDouble();
    double ngoDiscount = 0.0;

    // Get market reference price (simulate market intelligence)
    final marketPrice = _getMarketReferencePrice(farmer['crop'] as String? ?? '');

    // Apply market-based negotiation
    if (marketPrice < originalPrice) {
      negotiatedPrice = marketPrice + (originalPrice - marketPrice) * 0.7; // 30% concession
    } else {
      negotiatedPrice = originalPrice * 0.95; // 5% discount for competitive pricing
    }

    // Apply NGO priority discount
    if (buyerType.toLowerCase() == 'ngo') {
      ngoDiscount = negotiatedPrice * 0.05; // 5% social impact discount
      negotiatedPrice -= ngoDiscount;
    }

    // Calculate confidence score
    final confidence = _calculateNegotiationConfidence(farmer, buyerType);

    return {
      'originalPrice': originalPrice.toDouble(),
      'marketPrice': marketPrice,
      'finalPrice': negotiatedPrice,
      'ngoDiscount': ngoDiscount > 0 ? ngoDiscount : null,
      'savings': originalPrice.toDouble() - negotiatedPrice,
      'confidence': confidence,
      'reasoning': _generateNegotiationReasoning(farmer, buyerType, marketPrice, negotiatedPrice),
    };
  }

  /// Get market reference price for a crop
  static double _getMarketReferencePrice(String crop) {
    // Simulate market intelligence with realistic prices
    final marketPrices = {
      'tomato': 25.0,
      'onion': 18.0,
      'potato': 22.0,
      'rice': 35.0,
      'wheat': 28.0,
      'maize': 20.0,
      'banana': 30.0,
      'cabbage': 15.0,
      'carrot': 24.0,
      'chilli': 45.0,
      'soybean': 38.0,
      'cotton': 55.0,
      'sugarcane': 25.0,
    };

    return marketPrices[crop.toLowerCase()] ?? 25.0;
  }

  /// Calculate negotiation confidence
  static int _calculateNegotiationConfidence(Map<String, dynamic> farmer, String buyerType) {
    int confidence = 75; // Base confidence

    // Higher confidence for better quality
    final quality = farmer['qualityGrade'] as String? ?? 'C';
    if (quality.toUpperCase() == 'A') confidence += 10;
    else if (quality.toUpperCase() == 'B') confidence += 5;

    // Higher confidence for larger quantities
    final quantity = farmer['quantityKg'] as num? ?? 0;
    if (quantity >= 500) confidence += 5;

    // Higher confidence for NGOs (social impact)
    if (buyerType.toLowerCase() == 'ngo') confidence += 5;

    return confidence.clamp(0, 100);
  }

  /// Generate AI reasoning for the negotiation
  static String _generateNegotiationReasoning(
    Map<String, dynamic> farmer,
    String buyerType,
    double marketPrice,
    double negotiatedPrice,
  ) {
    final originalPrice = farmer['expectedPricePerKg'] as num? ?? 0.0;
    final crop = farmer['crop'] as String? ?? 'crop';

    final reasons = <String>[];

    if (marketPrice < originalPrice) {
      reasons.add('Market analysis shows $crop prices are trending lower');
    }

    if (buyerType.toLowerCase() == 'ngo') {
      reasons.add('NGO priority discount applied for social impact procurement');
    }

    final quality = farmer['qualityGrade'] as String? ?? 'C';
    if (quality.toUpperCase() == 'A') {
      reasons.add('Premium quality grade justifies competitive pricing');
    }

    final quantity = farmer['quantityKg'] as num? ?? 0;
    if (quantity >= 500) {
      reasons.add('Bulk quantity enables better negotiation leverage');
    }

    return reasons.isNotEmpty ? reasons.join('. ') : 'Optimized pricing based on market intelligence';
  }

  /// Create a purchase request in Firestore
  static Future<void> createPurchaseRequest(PurchaseRequest request) async {
    try {
      await _firestore.collection('purchase_requests').add(request.toMap());

      // Create notification for farmer
      await _firestore.collection('notifications').add({
        'userId': request.farmerId,
        'title': 'New Purchase Request',
        'message': '${request.buyerName} (${request.buyerType}) wants to buy your ${request.crop}',
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error creating purchase request: $e');
      rethrow;
    }
  }

  /// Get purchase requests for a buyer
  static Future<List<PurchaseRequest>> getBuyerPurchaseRequests(String buyerId) async {
    try {
      final snapshot = await _firestore
          .collection('purchase_requests')
          .where('buyerId', isEqualTo: buyerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return PurchaseRequest.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error getting buyer purchase requests: $e');
      return [];
    }
  }

  /// Get purchase requests for a farmer
  static Future<List<PurchaseRequest>> getFarmerPurchaseRequests(String farmerId) async {
    try {
      final snapshot = await _firestore
          .collection('purchase_requests')
          .where('farmerId', isEqualTo: farmerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return PurchaseRequest.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error getting farmer purchase requests: $e');
      return [];
    }
  }

  /// Update purchase request status
  static Future<void> updatePurchaseRequestStatus(String requestId, String status) async {
    try {
      await _firestore.collection('purchase_requests').doc(requestId).update({
        'status': status,
        if (status == 'confirmed') 'confirmedAt': DateTime.now().toIso8601String(),
        if (status == 'rejected') 'rejectedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating purchase request status: $e');
      rethrow;
    }
  }
}
