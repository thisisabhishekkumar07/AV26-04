import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/vendor_requirement.dart';
import '../services/farmer_crop_storage_service.dart';

class AiSellHubService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> loadFarmerProducts() async {
    try {
      // Priority 1: Try authenticated user's Firebase UID
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        final userSnapshot = await _firestore
            .collection('crop_listings')
            .where('farmerId', isEqualTo: userId)
            .get();

        if (userSnapshot.docs.isNotEmpty) {
          debugPrint('✅ Loaded ${userSnapshot.docs.length} crops for user: $userId');
          return userSnapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        }
      }

      // Priority 2: Try demo farmer ID (for testing)
      final demoSnapshot = await _firestore
          .collection('crop_listings')
          .where('farmerId', isEqualTo: 'demo_farmer_12345')
          .get();

      if (demoSnapshot.docs.isNotEmpty) {
        debugPrint('✅ Loaded ${demoSnapshot.docs.length} demo crops');
        return demoSnapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
      }

      // Fallback: SharedPreferences
      final listings = await FarmerCropStorageService.getCropListings();
      if (listings.isNotEmpty) {
        debugPrint('✅ Loaded ${listings.length} crops from SharedPreferences');
        return listings.map((listing) => listing.toJson()).toList();
      }

      debugPrint('⚠️ No crops found anywhere');
      return [];
    } catch (e) {
      debugPrint('❌ Error loading products: $e');
      // Final fallback to SharedPreferences
      try {
        final listings = await FarmerCropStorageService.getCropListings();
        return listings.map((listing) => listing.toJson()).toList();
      } catch (_) {
        return [];
      }
    }
  }

  Future<List<VendorRequirement>> findVendorMatches(Map<String, dynamic> product) async {
    try {
      final snapshot = await _firestore.collection('vendor_requirements').get();

      if (snapshot.docs.isEmpty) {
        // Return demo data if no vendors in Firestore
        return _getDemoVendors();
      }

      final vendors = snapshot.docs
          .map((doc) => VendorRequirement.fromMap(doc.data()))
          .toList();

      // Calculate match scores
      for (final vendor in vendors) {
        vendor.matchScore = _calculateMatchScore(product, vendor);
      }

      // Sort by match score descending
      vendors.sort((a, b) => b.matchScore.compareTo(a.matchScore));

      return vendors;
    } catch (e) {
      // Return demo data on error
      return _getDemoVendors();
    }
  }

  double _calculateMatchScore(Map<String, dynamic> product, VendorRequirement vendor) {
    double score = 0.0;

    // Crop exact match (40% weight)
    if (product['crop']?.toString().toLowerCase() == vendor.crop.toLowerCase()) {
      score += 40.0;
    }

    // Location match (20% weight)
    if (product['location']?.toString().toLowerCase() == vendor.location.toLowerCase()) {
      score += 20.0;
    }

    // Quantity compatibility (15% weight)
    final productQty = product['quantity'] ?? 0;
    if (productQty <= vendor.quantityNeeded) {
      score += 15.0;
    } else if (productQty <= vendor.quantityNeeded * 1.5) {
      score += 10.0;
    }

    // Price compatibility (15% weight)
    final expectedPrice = product['expectedPrice'] ?? 0.0;
    final offeredPrice = vendor.offeredPricePerKg;
    if (offeredPrice >= expectedPrice * 0.9) {
      score += 15.0;
    } else if (offeredPrice >= expectedPrice * 0.8) {
      score += 10.0;
    }

    // Reliability score (10% weight)
    score += (vendor.reliabilityScore / 10.0);

    return score.clamp(0.0, 100.0);
  }

  List<VendorRequirement> _getDemoVendors() {
    return [
      VendorRequirement(
        vendorId: 'demo1',
        vendorName: 'AgriCorp Wholesale',
        vendorPhone: '+91 9876543210',
        crop: 'Maize',
        location: 'Delhi',
        quantityNeeded: 5000,
        offeredPricePerKg: 25.0,
        reliabilityScore: 95.0,
        rating: 4.8,
        buyerType: 'Wholesale Distributor',
      ),
      VendorRequirement(
        vendorId: 'demo2',
        vendorName: 'FarmFresh Markets',
        vendorPhone: '+91 9876543211',
        crop: 'Rice',
        location: 'Mumbai',
        quantityNeeded: 2000,
        offeredPricePerKg: 45.0,
        reliabilityScore: 88.0,
        rating: 4.6,
        buyerType: 'Retail Chain',
      ),
      VendorRequirement(
        vendorId: 'demo3',
        vendorName: 'GreenValley Exports',
        vendorPhone: '+91 9876543212',
        crop: 'Wheat',
        location: 'Punjab',
        quantityNeeded: 10000,
        offeredPricePerKg: 22.0,
        reliabilityScore: 92.0,
        rating: 4.7,
        buyerType: 'Export Company',
      ),
      VendorRequirement(
        vendorId: 'demo4',
        vendorName: 'Local Agri Co-op',
        vendorPhone: '+91 9876543213',
        crop: 'Maize',
        location: 'Bihar',
        quantityNeeded: 3000,
        offeredPricePerKg: 23.0,
        reliabilityScore: 85.0,
        rating: 4.4,
        buyerType: 'Cooperative',
      ),
    ];
  }
}