import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/logistics_match.dart';
import 'auth_service.dart';

class LogisticsMatchService {
  static const String _transportRequestsKey = 'transport_requests';
  static const String _buyerDemandKey = 'buyer_demand_requests';
  static const String _savedFarmerCropKey = 'saved_farmer_crop';
  static const String _savedFarmerLocationKey = 'saved_farmer_location';
  static const String _savedFarmerQuantityKey = 'saved_farmer_quantity_kg';

  static Future<void> saveTransportRequest({
    required String farmerName,
    required String location,
    required String crop,
    required double quantityKg,
    required DateTime createdAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_transportRequestsKey);
    final current = raw != null ? json.decode(raw) as List<dynamic> : <dynamic>[];
    final request = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'farmerName': farmerName,
      'location': location,
      'crop': crop,
      'quantityKg': quantityKg,
      'needsTransport': true,
      'status': 'open',
      'createdAt': createdAt.toIso8601String(),
    };
    current.add(request);
    await prefs.setString(_transportRequestsKey, json.encode(current));
    await prefs.setString(_savedFarmerCropKey, crop);
    await prefs.setString(_savedFarmerLocationKey, location);
    await prefs.setDouble(_savedFarmerQuantityKey, quantityKg);
  }

  static Future<List<LogisticsMatch>> fetchFarmerMatches({
    String providerState = 'Bihar',
    double providerCapacityTons = 5.0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final rawRequests = prefs.getString(_transportRequestsKey);
    final matches = <LogisticsMatch>[];

    if (rawRequests != null) {
      final savedRequests = json.decode(rawRequests) as List<dynamic>;
      for (final item in savedRequests) {
        if (item is Map<String, dynamic>) {
          final status = item['status'] as String? ?? 'open';
          final needsTransport = item['needsTransport'] as bool? ?? true;
          if (status == 'open' && needsTransport) {
            final createdAt = item['createdAt'] != null
                ? DateTime.tryParse(item['createdAt'] as String)
                : null;
            final quantityKg = (item['quantityKg'] as num?)?.toDouble() ?? 0.0;
            final score = _calculateScore(
              providerState: providerState,
              location: item['location'] as String? ?? '',
              crop: item['crop'] as String? ?? '',
              quantityKg: quantityKg,
              providerCapacityTons: providerCapacityTons,
              createdAt: createdAt,
            );
            matches.add(LogisticsMatch(
              id: item['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
              name: item['farmerName'] as String? ?? 'Farmer',
              roleType: 'farmer',
              location: item['location'] as String? ?? 'Unknown',
              crop: item['crop'] as String? ?? 'Unknown',
              quantityKg: quantityKg,
              requirementText: 'Needs transport for ${item['crop']} (${quantityKg.toStringAsFixed(0)} kg)',
              score: score,
              ratingLabel: _ratingLabel(score),
              matchReason: 'Live transport request',
              isDemoData: false,
              phone: null,
              distanceKm: null,
              estimatedFare: null,
              createdAt: createdAt,
            ));
          }
        }
      }
    }

    if (matches.isEmpty) {
      final savedCrop = prefs.getString(_savedFarmerCropKey);
      final savedLocation = prefs.getString(_savedFarmerLocationKey);
      final savedQuantity = prefs.getDouble(_savedFarmerQuantityKey);
      if (savedCrop != null && savedLocation != null && savedQuantity != null) {
        final score = _calculateScore(
          providerState: providerState,
          location: savedLocation,
          crop: savedCrop,
          quantityKg: savedQuantity,
          providerCapacityTons: providerCapacityTons,
          createdAt: DateTime.now(),
        );
        matches.add(LogisticsMatch(
          id: 'profile_transport',
          name: await AuthService.getSavedName(),
          roleType: 'farmer',
          location: savedLocation,
          crop: savedCrop,
          quantityKg: savedQuantity,
          requirementText: 'Needs transport for $savedCrop (${savedQuantity.toStringAsFixed(0)} kg)',
          score: score,
          ratingLabel: _ratingLabel(score),
          matchReason: 'Saved farmer profile request',
          isDemoData: false,
          phone: null,
          distanceKm: null,
          estimatedFare: null,
          createdAt: DateTime.now(),
        ));
      }
    }

    if (matches.isNotEmpty) {
      matches.sort((a, b) => b.score.compareTo(a.score));
      return matches;
    }

    return _demoFarmerMatches(providerState, providerCapacityTons);
  }

  static Future<List<LogisticsMatch>> fetchBuyerMatches({
    String providerState = 'Bihar',
    double providerCapacityTons = 5.0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final rawDemands = prefs.getString(_buyerDemandKey);
    final matches = <LogisticsMatch>[];

    if (rawDemands != null) {
      final savedDemands = json.decode(rawDemands) as List<dynamic>;
      for (final item in savedDemands) {
        if (item is Map<String, dynamic>) {
          final createdAt = item['createdAt'] != null
              ? DateTime.tryParse(item['createdAt'] as String)
              : null;
          final quantityKg = (item['quantityKg'] as num?)?.toDouble() ?? 0.0;
          final score = _calculateScore(
            providerState: providerState,
            location: item['location'] as String? ?? '',
            crop: item['crop'] as String? ?? '',
            quantityKg: quantityKg,
            providerCapacityTons: providerCapacityTons,
            createdAt: createdAt,
          );
          matches.add(LogisticsMatch(
            id: item['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
            name: item['buyerName'] as String? ?? 'Buyer',
            roleType: 'buyer',
            location: item['location'] as String? ?? 'Unknown',
            crop: item['crop'] as String? ?? 'Unknown',
            quantityKg: quantityKg,
            requirementText: 'Needs purchase of ${item['crop']} (${quantityKg.toStringAsFixed(0)} kg)',
            score: score,
            ratingLabel: _ratingLabel(score),
            matchReason: 'Live buyer demand',
            isDemoData: false,
            phone: null,
            distanceKm: null,
            estimatedFare: null,
            createdAt: createdAt,
          ));
        }
      }
    }

    if (matches.isNotEmpty) {
      matches.sort((a, b) => b.score.compareTo(a.score));
      return matches;
    }

    return _demoBuyerMatches(providerState, providerCapacityTons);
  }

  static int _calculateScore({
    required String providerState,
    required String location,
    required String crop,
    required double quantityKg,
    required double providerCapacityTons,
    DateTime? createdAt,
  }) {
    int score = 0;
    final normalizedLocation = location.toLowerCase();
    final normalizedState = providerState.toLowerCase();

    if (normalizedLocation.contains(normalizedState)) {
      score += 35;
    } else if (_sameRegion(normalizedLocation, normalizedState)) {
      score += 20;
    }

    const supportedCrops = [
      'tomato', 'potato', 'onion', 'wheat', 'rice', 'maize', 'cabbage', 'soybean', 'carrot', 'chilli', 'brinjal', 'cucumber',
    ];
    if (supportedCrops.contains(crop.toLowerCase())) {
      score += 25;
    }

    final requiredTons = quantityKg / 1000;
    if (providerCapacityTons >= requiredTons) {
      score += 25;
    } else if (providerCapacityTons >= requiredTons * 0.75) {
      score += 15;
    }

    if (createdAt != null) {
      final age = DateTime.now().difference(createdAt).inDays;
      if (age <= 3) {
        score += 15;
      } else if (age <= 7) {
        score += 8;
      }
    }

    return score.clamp(0, 100);
  }

  static String _ratingLabel(int score) {
    if (score >= 90) return 'Excellent';
    if (score >= 75) return 'Good';
    if (score >= 60) return 'Fair';
    return 'Low';
  }

  static bool _sameRegion(String location, String state) {
    final north = ['punjab', 'haryana', 'uttar pradesh', 'bihar', 'rajasthan', 'himachal pradesh', 'uttarakhand', 'delhi'];
    final south = ['andhra pradesh', 'telangana', 'karnataka', 'tamil nadu', 'kerala'];
    final west = ['maharashtra', 'gujarat', 'goa'];
    final east = ['west bengal', 'odisha', 'jharkhand', 'assam'];

    for (final region in [north, south, west, east]) {
      final inLocation = region.any((stateName) => location.contains(stateName));
      final inTarget = region.contains(state);
      if (inLocation && inTarget) return true;
    }
    return false;
  }

  static List<LogisticsMatch> _demoFarmerMatches(String providerState, double providerCapacityTons) {
    return [
      LogisticsMatch(
        id: 'demo-f1',
        name: 'Rajnish Kumar',
        roleType: 'farmer',
        location: 'Bihar',
        crop: 'Wheat',
        quantityKg: 2000,
        requirementText: 'Needs transport for Wheat (2000 kg)',
        score: 91,
        ratingLabel: 'Excellent',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876501001',
        distanceKm: 120,
        estimatedFare: 4200,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      LogisticsMatch(
        id: 'demo-f2',
        name: 'Ramesh Yadav',
        roleType: 'farmer',
        location: 'Bihar',
        crop: 'Maize',
        quantityKg: 4000,
        requirementText: 'Needs transport for Maize (4000 kg)',
        score: 91,
        ratingLabel: 'Excellent',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876501007',
        distanceKm: 180,
        estimatedFare: 7600,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      LogisticsMatch(
        id: 'demo-f3',
        name: 'Priya Devi',
        roleType: 'farmer',
        location: 'Punjab',
        crop: 'Rice',
        quantityKg: 5000,
        requirementText: 'Needs transport for Rice (5000 kg)',
        score: 74,
        ratingLabel: 'Good',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876501002',
        distanceKm: 260,
        estimatedFare: 9800,
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
      LogisticsMatch(
        id: 'demo-f4',
        name: 'Meena Kumari',
        roleType: 'farmer',
        location: 'Rajasthan',
        crop: 'Onion',
        quantityKg: 3000,
        requirementText: 'Needs transport for Onion (3000 kg)',
        score: 74,
        ratingLabel: 'Good',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876501004',
        distanceKm: 220,
        estimatedFare: 6600,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }

  static List<LogisticsMatch> _demoBuyerMatches(String providerState, double providerCapacityTons) {
    return [
      LogisticsMatch(
        id: 'demo-b1',
        name: 'Fresh Mart India',
        roleType: 'buyer',
        location: 'Maharashtra',
        crop: 'Tomato',
        quantityKg: 500,
        requirementText: 'Wants to buy Tomato (500 kg)',
        score: 88,
        ratingLabel: 'Excellent',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876502001',
        distanceKm: 380,
        estimatedFare: 1900,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      LogisticsMatch(
        id: 'demo-b2',
        name: 'AgriBazaar Pvt Ltd',
        roleType: 'buyer',
        location: 'Uttar Pradesh',
        crop: 'Rice',
        quantityKg: 8000,
        requirementText: 'Wants to buy Rice (8000 kg)',
        score: 85,
        ratingLabel: 'Excellent',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876502005',
        distanceKm: 150,
        estimatedFare: 5400,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      LogisticsMatch(
        id: 'demo-b3',
        name: 'Green Grocers',
        roleType: 'buyer',
        location: 'Delhi',
        crop: 'Onion',
        quantityKg: 2000,
        requirementText: 'Wants to buy Onion (2000 kg)',
        score: 76,
        ratingLabel: 'Good',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876502003',
        distanceKm: 220,
        estimatedFare: 3300,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      LogisticsMatch(
        id: 'demo-b4',
        name: 'Mandi Direct',
        roleType: 'buyer',
        location: 'Bihar',
        crop: 'Maize',
        quantityKg: 5000,
        requirementText: 'Wants to buy Maize (5000 kg)',
        score: 72,
        ratingLabel: 'Good',
        matchReason: 'Demo match',
        isDemoData: true,
        phone: '9876502007',
        distanceKm: 120,
        estimatedFare: 3600,
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
    ];
  }
}
