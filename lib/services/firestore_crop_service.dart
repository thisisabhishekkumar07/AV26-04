import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const String demoFarmerId = 'demo_farmer_12345';
const String demoFarmerName = 'Demo Farmer';

class FirestoreCropService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Save crop to Firestore with current user's Firebase UID (or demo if not authenticated)
  Future<void> saveCropToFirestore({
    required String cropName,
    required double quantityKg,
    required String location,
    required double expectedPricePerKg,
    required String qualityGrade,
    required DateTime harvestDate,
    required String farmerName,
  }) async {
    try {
      // Use current user's UID if authenticated, otherwise use demo ID
      final userId = _auth.currentUser?.uid ?? demoFarmerId;
      final userName = _auth.currentUser?.displayName ?? farmerName;

      await _firestore.collection('crop_listings').add({
        'farmerId': userId,
        'farmerName': userName,
        'crop': cropName,
        'quantityKg': quantityKg,
        'location': location,
        'expectedPricePerKg': expectedPricePerKg,
        'qualityGrade': qualityGrade,
        'harvestDate': harvestDate.toIso8601String(),
        'needsTransport': false,
        'status': 'open',
        'createdAt': DateTime.now().toIso8601String(),
      });
      print('✅ Crop saved to Firestore for user: $userId with quantity: $quantityKg kg');
    } catch (e) {
      print('❌ Error saving crop to Firestore: $e');
      rethrow;
    }
  }
}
