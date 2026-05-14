import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseDemoInitializer {
  static const String _demoUserId = 'demo_farmer_12345';

  static Future<void> initializeDemoData() async {
    try {
      // Check if already initialized
      // For demo, we'll skip the preference check and always ensure demo data exists

      final firestore = FirebaseFirestore.instance;

      // 1. Create demo vendor requirements if not exist
      final vendorRef = firestore.collection('vendor_requirements');
      final vendorSnapshot = await vendorRef.limit(1).get();

      if (vendorSnapshot.docs.isEmpty) {
        await _createDemoVendors();
      }

      // 2. Create demo crop listings
      await _createDemoCropListings();
    } catch (e) {
      print('Error initializing demo data: $e');
    }
  }

  static Future<void> _createDemoVendors() async {
    final firestore = FirebaseFirestore.instance;
    final demoVendors = [
      {
        'vendorId': 'vendor_001',
        'vendorName': 'AgriCorp Wholesale',
        'vendorPhone': '+91 9876543210',
        'crop': 'Wheat',
        'location': 'Delhi',
        'quantityNeeded': 5000,
        'offeredPricePerKg': 28.0,
        'reliabilityScore': 95.0,
        'rating': 4.8,
        'buyerType': 'Wholesale Distributor',
      },
      {
        'vendorId': 'vendor_002',
        'vendorName': 'FarmFresh Markets',
        'vendorPhone': '+91 9876543211',
        'crop': 'Rice',
        'location': 'Mumbai',
        'quantityNeeded': 2000,
        'offeredPricePerKg': 48.0,
        'reliabilityScore': 88.0,
        'rating': 4.6,
        'buyerType': 'Retail Chain',
      },
      {
        'vendorId': 'vendor_003',
        'vendorName': 'GreenValley Exports',
        'vendorPhone': '+91 9876543212',
        'crop': 'Wheat',
        'location': 'Punjab',
        'quantityNeeded': 10000,
        'offeredPricePerKg': 25.0,
        'reliabilityScore': 92.0,
        'rating': 4.7,
        'buyerType': 'Export Company',
      },
    ];

    for (final vendor in demoVendors) {
      await firestore.collection('vendor_requirements').add(vendor);
    }
    print('✅ Demo vendors created');
  }

  static Future<void> _createDemoCropListings() async {
    final firestore = FirebaseFirestore.instance;
    final demoCrops = [
      {
        'farmerId': _demoUserId,
        'farmerName': 'Rajesh Kumar',
        'crop': 'Wheat',
        'quantityKg': 500,
        'location': 'Punjab',
        'expectedPricePerKg': 26.0,
        'qualityGrade': 'A',
        'harvestDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'farmerId': _demoUserId,
        'farmerName': 'Rajesh Kumar',
        'crop': 'Rice',
        'quantityKg': 300,
        'location': 'Punjab',
        'expectedPricePerKg': 42.0,
        'qualityGrade': 'A',
        'harvestDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'farmerId': _demoUserId,
        'farmerName': 'Rajesh Kumar',
        'crop': 'Maize',
        'quantityKg': 400,
        'location': 'Haryana',
        'expectedPricePerKg': 24.0,
        'qualityGrade': 'B',
        'harvestDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final crop in demoCrops) {
      // Check if crop already exists before adding
      final existing = await firestore
          .collection('crop_listings')
          .where('farmerId', isEqualTo: _demoUserId)
          .where('crop', isEqualTo: crop['crop'])
          .limit(1)
          .get();

      if (existing.docs.isEmpty) {
        await firestore.collection('crop_listings').add(crop);
      }
    }
    print('✅ Demo crops created');
  }
}
