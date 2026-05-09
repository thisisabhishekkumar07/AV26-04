import '../models/match_result.dart';

/// Optimal matching service.
/// Scoring based on AGRICONNECT.md specification.
///
/// Farmer ↔ Buyer:   commodity(40) + quantity(30) + state(20) + rating(10)
/// Farmer ↔ Logistics: state(35) + capacity(30) + rating(15) + price(20)
class MatchService {
  // ─── Simulated Data Pools ─────────────────────────────────────────────────

  static const List<Map<String, dynamic>> _farmers = [
    // Added perfect match for Vendor (Maharashtra/Tomato/500kg)
    {'id': 'f0', 'name': 'Rajesh Patil', 'state': 'Maharashtra', 'phone': '9876501000', 'crop': 'Tomato', 'qty': 500, 'rating': 5.0},
    {'id': 'f1', 'name': 'Rajnish Kumar', 'state': 'Bihar', 'phone': '9876501001', 'crop': 'Wheat', 'qty': 2000, 'rating': 4.5},
    {'id': 'f2', 'name': 'Priya Devi', 'state': 'Punjab', 'phone': '9876501002', 'crop': 'Rice', 'qty': 5000, 'rating': 4.8},
    {'id': 'f3', 'name': 'Suresh Patel', 'state': 'Gujarat', 'phone': '9876501003', 'crop': 'Tomato', 'qty': 800, 'rating': 4.2},
    {'id': 'f4', 'name': 'Meena Kumari', 'state': 'Rajasthan', 'phone': '9876501004', 'crop': 'Onion', 'qty': 3000, 'rating': 4.6},
    {'id': 'f5', 'name': 'Arjun Singh', 'state': 'Uttar Pradesh', 'phone': '9876501005', 'crop': 'Sugarcane', 'qty': 10000, 'rating': 4.1},
    {'id': 'f6', 'name': 'Kavitha Reddy', 'state': 'Andhra Pradesh', 'phone': '9876501006', 'crop': 'Cotton', 'qty': 1500, 'rating': 4.7},
    {'id': 'f7', 'name': 'Ramesh Yadav', 'state': 'Bihar', 'phone': '9876501007', 'crop': 'Maize', 'qty': 4000, 'rating': 4.3},
  ];

  static const List<Map<String, dynamic>> _buyers = [
    // Added perfect match for Farmer (Bihar/Maize/4000kg)
    {'id': 'b0', 'name': 'AgriSeva Direct', 'state': 'Bihar', 'phone': '9876502000', 'crop': 'Maize', 'qty': 4000, 'rating': 5.0},
    {'id': 'b1', 'name': 'Fresh Mart India', 'state': 'Maharashtra', 'phone': '9876502001', 'crop': 'Tomato', 'qty': 500, 'rating': 4.7},
    {'id': 'b2', 'name': 'Punjab Grain Co.', 'state': 'Punjab', 'phone': '9876502002', 'crop': 'Wheat', 'qty': 3000, 'rating': 4.9},
    {'id': 'b3', 'name': 'Green Grocers', 'state': 'Delhi', 'phone': '9876502003', 'crop': 'Onion', 'qty': 2000, 'rating': 4.5},
    {'id': 'b4', 'name': 'Spice Route LLC', 'state': 'Rajasthan', 'phone': '9876502004', 'crop': 'Chilli', 'qty': 1000, 'rating': 4.3},
    {'id': 'b5', 'name': 'AgriBazaar Pvt Ltd', 'state': 'Uttar Pradesh', 'phone': '9876502005', 'crop': 'Rice', 'qty': 8000, 'rating': 4.8},
    {'id': 'b6', 'name': 'Coastal Exports', 'state': 'Andhra Pradesh', 'phone': '9876502006', 'crop': 'Cotton', 'qty': 2000, 'rating': 4.6},
    {'id': 'b7', 'name': 'Mandi Direct', 'state': 'Bihar', 'phone': '9876502007', 'crop': 'Maize', 'qty': 5000, 'rating': 4.4},
  ];

  static const List<Map<String, dynamic>> _logistics = [
    {'id': 'l1', 'name': 'SpeedCargo India', 'state': 'Maharashtra', 'phone': '9876503001', 'vehicle': 'Truck', 'capacity': 10.0, 'range': 500, 'pricePerKm': 18.0, 'rating': 4.6},
    {'id': 'l2', 'name': 'Punjab Truckers', 'state': 'Punjab', 'phone': '9876503002', 'vehicle': 'Refrigerated Van', 'capacity': 5.0, 'range': 300, 'pricePerKm': 25.0, 'rating': 4.8},
    {'id': 'l3', 'name': 'KisanTransport', 'state': 'Bihar', 'phone': '9876503003', 'vehicle': 'Mini-Truck', 'capacity': 3.0, 'range': 200, 'pricePerKm': 12.0, 'rating': 4.3},
    {'id': 'l4', 'name': 'RajLogistics', 'state': 'Rajasthan', 'phone': '9876503004', 'vehicle': 'Tractor', 'capacity': 4.0, 'range': 150, 'pricePerKm': 8.0, 'rating': 4.1},
    {'id': 'l5', 'name': 'National FreightCo', 'state': 'Uttar Pradesh', 'phone': '9876503005', 'vehicle': 'Truck', 'capacity': 15.0, 'range': 1000, 'pricePerKm': 20.0, 'rating': 4.7},
    {'id': 'l6', 'name': 'South Cargo Express', 'state': 'Andhra Pradesh', 'phone': '9876503006', 'vehicle': 'Truck', 'capacity': 8.0, 'range': 600, 'pricePerKm': 16.0, 'rating': 4.5},
    {'id': 'l7', 'name': 'Gujarat Fleet Services', 'state': 'Gujarat', 'phone': '9876503007', 'vehicle': 'Refrigerated Van', 'capacity': 6.0, 'range': 400, 'pricePerKm': 22.0, 'rating': 4.4},
  ];

  // ─── Public API ────────────────────────────────────────────────────────────

  /// Matches for a Farmer — returns top Buyers and top Logistics providers.
  static Map<String, List<MatchResult>> getMatchesForFarmer({
    String farmerState = 'Bihar',
    String farmerCrop = 'Wheat',
    double farmerQtyKg = 2000,
  }) {
    final buyers = _buyers.map((b) {
      final score = _scoreFarmerBuyer(
        farmerState: farmerState,
        farmerCrop: farmerCrop,
        farmerQtyKg: farmerQtyKg,
        buyerState: b['state'] as String,
        buyerCrop: b['crop'] as String,
        buyerQtyKg: (b['qty'] as num).toDouble(),
        buyerRating: (b['rating'] as num).toDouble(),
      );
      return MatchResult(
        id: b['id'] as String,
        name: b['name'] as String,
        role: 'buyer',
        detail: 'Needs ${b['qty']} kg of ${b['crop']}',
        state: b['state'] as String,
        phone: b['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: b['crop'] as String,
      );
    }).toList();

    final logistics = _logistics.map((l) {
      final score = _scoreFarmerLogistics(
        farmerState: farmerState,
        farmerQtyKg: farmerQtyKg,
        logState: l['state'] as String,
        logCapacityTons: (l['capacity'] as num).toDouble(),
        logRating: (l['rating'] as num).toDouble(),
        logPricePerKm: (l['pricePerKm'] as num).toDouble(),
      );
      return MatchResult(
        id: l['id'] as String,
        name: l['name'] as String,
        role: 'logistics',
        detail: '${l['vehicle']} • ${l['capacity']} ton • ₹${l['pricePerKm']}/km',
        state: l['state'] as String,
        phone: l['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: l['vehicle'] as String,
      );
    }).toList();

    buyers.sort((a, b) => b.score.compareTo(a.score));
    logistics.sort((a, b) => b.score.compareTo(a.score));

    return {
      'buyers': buyers,
      'logistics': logistics,
    };
  }

  /// Matches for a Buyer — returns top Farmers and top Logistics providers.
  static Map<String, List<MatchResult>> getMatchesForBuyer({
    String buyerState = 'Maharashtra',
    String buyerCrop = 'Tomato',
    double buyerQtyKg = 500,
  }) {
    final farmers = _farmers.map((f) {
      final score = _scoreFarmerBuyer(
        farmerState: f['state'] as String,
        farmerCrop: f['crop'] as String,
        farmerQtyKg: (f['qty'] as num).toDouble(),
        buyerState: buyerState,
        buyerCrop: buyerCrop,
        buyerQtyKg: buyerQtyKg,
        buyerRating: (f['rating'] as num).toDouble(),
      );
      return MatchResult(
        id: f['id'] as String,
        name: f['name'] as String,
        role: 'farmer',
        detail: 'Grows ${f['crop']} • ${f['qty']} kg available',
        state: f['state'] as String,
        phone: f['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: f['crop'] as String,
      );
    }).toList();

    final logistics = _logistics.map((l) {
      final score = _scoreFarmerLogistics(
        farmerState: buyerState,
        farmerQtyKg: buyerQtyKg,
        logState: l['state'] as String,
        logCapacityTons: (l['capacity'] as num).toDouble(),
        logRating: (l['rating'] as num).toDouble(),
        logPricePerKm: (l['pricePerKm'] as num).toDouble(),
      );
      return MatchResult(
        id: l['id'] as String,
        name: l['name'] as String,
        role: 'logistics',
        detail: '${l['vehicle']} • ${l['capacity']} ton • ₹${l['pricePerKm']}/km',
        state: l['state'] as String,
        phone: l['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: l['vehicle'] as String,
      );
    }).toList();

    farmers.sort((a, b) => b.score.compareTo(a.score));
    logistics.sort((a, b) => b.score.compareTo(a.score));

    return {
      'farmers': farmers,
      'logistics': logistics,
    };
  }

  /// Matches for a Logistics Provider — returns top Farmers + top Buyers.
  static Map<String, List<MatchResult>> getMatchesForLogistics({
    String logState = 'Bihar',
    double logCapacityTons = 5.0,
    double logPricePerKm = 15.0,
  }) {
    final farmers = _farmers.map((f) {
      final score = _scoreFarmerLogistics(
        farmerState: f['state'] as String,
        farmerQtyKg: (f['qty'] as num).toDouble(),
        logState: logState,
        logCapacityTons: logCapacityTons,
        logRating: 4.5,
        logPricePerKm: logPricePerKm,
      );
      return MatchResult(
        id: f['id'] as String,
        name: f['name'] as String,
        role: 'farmer',
        detail: 'Needs transport • ${f['qty']} kg of ${f['crop']}',
        state: f['state'] as String,
        phone: f['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: f['crop'] as String,
      );
    }).toList();

    final buyers = _buyers.map((b) {
      final score = _scoreFarmerBuyer(
        farmerState: logState,
        farmerCrop: 'Wheat',
        farmerQtyKg: logCapacityTons * 1000,
        buyerState: b['state'] as String,
        buyerCrop: b['crop'] as String,
        buyerQtyKg: (b['qty'] as num).toDouble(),
        buyerRating: (b['rating'] as num).toDouble(),
      );
      return MatchResult(
        id: b['id'] as String,
        name: b['name'] as String,
        role: 'buyer',
        detail: 'Buying ${b['qty']} kg of ${b['crop']}',
        state: b['state'] as String,
        phone: b['phone'] as String,
        score: score,
        scoreLabel: MatchResult.labelFor(score),
        tag: b['crop'] as String,
      );
    }).toList();

    farmers.sort((a, b) => b.score.compareTo(a.score));
    buyers.sort((a, b) => b.score.compareTo(a.score));

    return {
      'farmers': farmers,
      'buyers': buyers,
    };
  }

  // ─── Scoring Functions ────────────────────────────────────────────────────

  /// Farmer ↔ Buyer: commodity(40) + quantity(30) + state(20) + rating(10)
  static int _scoreFarmerBuyer({
    required String farmerState,
    required String farmerCrop,
    required double farmerQtyKg,
    required String buyerState,
    required String buyerCrop,
    required double buyerQtyKg,
    required double buyerRating,
  }) {
    int score = 0;

    // Commodity overlap (40 pts)
    if (farmerCrop.toLowerCase() == buyerCrop.toLowerCase()) {
      score += 40;
    } else if (_partialCropMatch(farmerCrop, buyerCrop)) {
      score += 20;
    }

    // Quantity compatibility (30 pts) — buyer needs ≤ what farmer has
    if (buyerQtyKg <= farmerQtyKg) {
      score += 30;
    } else if (buyerQtyKg <= farmerQtyKg * 1.5) {
      score += 15;
    }

    // State proximity (20 pts)
    if (farmerState == buyerState) {
      score += 20;
    } else if (_sameRegion(farmerState, buyerState)) {
      score += 10;
    }

    // Buyer rating (10 pts)
    score += ((buyerRating / 5.0) * 10).round();

    return score.clamp(0, 100);
  }

  /// Farmer ↔ Logistics: state(35) + capacity(30) + rating(15) + price(20)
  static int _scoreFarmerLogistics({
    required String farmerState,
    required double farmerQtyKg,
    required String logState,
    required double logCapacityTons,
    required double logRating,
    required double logPricePerKm,
  }) {
    int score = 0;

    // State service match (35 pts)
    if (farmerState == logState) {
      score += 35;
    } else if (_sameRegion(farmerState, logState)) {
      score += 18;
    }

    // Capacity fit (30 pts) — logistics can carry what farmer needs to ship
    final neededTons = farmerQtyKg / 1000;
    if (logCapacityTons >= neededTons) {
      score += 30;
    } else if (logCapacityTons >= neededTons * 0.5) {
      score += 15;
    }

    // Provider rating (15 pts)
    score += ((logRating / 5.0) * 15).round();

    // Price competitiveness (20 pts) — lower price = higher score
    // Baseline: ₹25/km = 0 pts, ₹8/km = 20 pts
    final priceScore = ((25 - logPricePerKm) / (25 - 8) * 20).round();
    score += priceScore.clamp(0, 20);

    return score.clamp(0, 100);
  }

  static bool _partialCropMatch(String a, String b) {
    final al = a.toLowerCase();
    final bl = b.toLowerCase();
    return al.contains(bl) || bl.contains(al);
  }

  static const _northIndia = ['Punjab', 'Haryana', 'Uttar Pradesh', 'Bihar', 'Rajasthan', 'Himachal Pradesh', 'Uttarakhand', 'Delhi'];
  static const _southIndia = ['Andhra Pradesh', 'Telangana', 'Karnataka', 'Tamil Nadu', 'Kerala'];
  static const _westIndia = ['Maharashtra', 'Gujarat', 'Goa'];
  static const _eastIndia = ['West Bengal', 'Odisha', 'Jharkhand', 'Assam'];

  static bool _sameRegion(String s1, String s2) {
    for (final region in [_northIndia, _southIndia, _westIndia, _eastIndia]) {
      if (region.contains(s1) && region.contains(s2)) return true;
    }
    return false;
  }
}
