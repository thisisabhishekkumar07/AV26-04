import 'dart:math';

class ProduceMatch {
  final String buyerName;
  final String crop;
  final double requestedQuantity;
  final double offeredPricePerKg;
  final double distanceKm;
  final double matchScore;

  ProduceMatch({
    required this.buyerName,
    required this.crop,
    required this.requestedQuantity,
    required this.offeredPricePerKg,
    required this.distanceKm,
    required this.matchScore,
  });
}

class LogisticsMatch {
  final String providerName;
  final String vehicleType;
  final double capacityTons;
  final double pricePerKm;
  final double etaHours;
  final double matchScore;

  LogisticsMatch({
    required this.providerName,
    required this.vehicleType,
    required this.capacityTons,
    required this.pricePerKm,
    required this.etaHours,
    required this.matchScore,
  });
}

class MatchingEngine {
  static final Random _random = Random();

  /// Simulates finding the best buyers for a farmer's produce.
  /// Ranks them based on: crop match, quantity compatibility, price competitiveness,
  /// and distance/logistics convenience.
  ///
  /// These matches are generated from mock buyer data only.
  /// They are not based on persisted logistics bookings or saved requests.
  static Future<List<ProduceMatch>> findOptimalBuyers({
    required String crop,
    required double quantityAvailableKg,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    List<ProduceMatch> mockBuyers = [
      ProduceMatch(
        buyerName: 'FreshMart Retailers',
        crop: crop,
        requestedQuantity: quantityAvailableKg * 0.8,
        offeredPricePerKg: _random.nextDouble() * 10 + 20, // ₹20 to ₹30
        distanceKm: _random.nextDouble() * 50 + 5, // 5km to 55km
        matchScore: 0,
      ),
      ProduceMatch(
        buyerName: 'City WholeSalers',
        crop: crop,
        requestedQuantity: quantityAvailableKg * 1.5,
        offeredPricePerKg: _random.nextDouble() * 5 + 15, // ₹15 to ₹20
        distanceKm: _random.nextDouble() * 100 + 20, // 20km to 120km
        matchScore: 0,
      ),
      ProduceMatch(
        buyerName: 'Green Leaf Restaurants',
        crop: crop,
        requestedQuantity: quantityAvailableKg * 0.3,
        offeredPricePerKg: _random.nextDouble() * 15 + 25, // ₹25 to ₹40
        distanceKm: _random.nextDouble() * 20 + 2, // 2km to 22km
        matchScore: 0,
      ),
    ];

    // Calculate dynamic match score: Higher price is good, lower distance is good.
    for (var i = 0; i < mockBuyers.length; i++) {
      final b = mockBuyers[i];
      final score = (b.offeredPricePerKg * 2) - (b.distanceKm * 0.5);
      mockBuyers[i] = ProduceMatch(
        buyerName: b.buyerName,
        crop: b.crop,
        requestedQuantity: b.requestedQuantity,
        offeredPricePerKg: b.offeredPricePerKg,
        distanceKm: b.distanceKm,
        matchScore: score,
      );
    }

    // Sort by descending match score
    mockBuyers.sort((a, b) => b.matchScore.compareTo(a.matchScore));

    return mockBuyers;
  }

  /// Simulates finding the best logistics providers for transport.
  /// Ranks them based on price, capacity match, and ETA.
  static Future<List<LogisticsMatch>> findOptimalLogistics({
    required double requiredCapacityTons,
    required double distanceKm,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    List<LogisticsMatch> mockProviders = [
      LogisticsMatch(
        providerName: 'Express Agri Cargo',
        vehicleType: 'Pickup',
        capacityTons: 2.0,
        pricePerKm: 25.0,
        etaHours: 1.5,
        matchScore: 0,
      ),
      LogisticsMatch(
        providerName: 'Highway Kings',
        vehicleType: 'Large Truck',
        capacityTons: 10.0,
        pricePerKm: 60.0,
        etaHours: 4.0,
        matchScore: 0,
      ),
      LogisticsMatch(
        providerName: 'Local Farm Transit',
        vehicleType: 'Tractor',
        capacityTons: 5.0,
        pricePerKm: 18.0,
        etaHours: 2.5,
        matchScore: 0,
      ),
    ];

    // Calculate score
    for (var i = 0; i < mockProviders.length; i++) {
      final p = mockProviders[i];
      // Penalize if capacity is lower than required, highly penalize ETA and high prices
      double capacityPenalty = p.capacityTons < requiredCapacityTons ? -50 : 10;
      double score = 100 - (p.pricePerKm * 0.5) - (p.etaHours * 5) + capacityPenalty;

      mockProviders[i] = LogisticsMatch(
        providerName: p.providerName,
        vehicleType: p.vehicleType,
        capacityTons: p.capacityTons,
        pricePerKm: p.pricePerKm,
        etaHours: p.etaHours,
        matchScore: score,
      );
    }

    mockProviders.sort((a, b) => b.matchScore.compareTo(a.matchScore));

    return mockProviders;
  }
}
