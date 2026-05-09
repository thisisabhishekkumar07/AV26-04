import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farmer_crop_listing.dart';

class FarmerCropStorageService {
  static const String _listingsKey = 'farmer_crop_listings';

  static Future<void> saveCropListing(FarmerCropListing listing) => FarmerCropStorageService()._saveCropListing(listing);
  static Future<List<FarmerCropListing>> getCropListings() => FarmerCropStorageService()._getCropListings();
  static Future<void> updateCropListingStatus(String id, String status) => FarmerCropStorageService()._updateCropListingStatus(id, status);
  static Future<void> updateNegotiatedPrice(String id, double negotiatedPrice) => FarmerCropStorageService()._updateNegotiatedPrice(id, negotiatedPrice);
  static Future<void> clearListings() => FarmerCropStorageService()._clearListings();

  Future<void> _saveCropListing(FarmerCropListing listing) async {
    final prefs = await SharedPreferences.getInstance();
    final listings = await _getCropListings();
    listings.add(listing);
    final jsonList = listings.map((l) => l.toJson()).toList();
    await prefs.setString(_listingsKey, jsonEncode(jsonList));
    await prefs.setString('lastSelectedCrop', listing.crop);
  }

  Future<List<FarmerCropListing>> _getCropListings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_listingsKey);
    if (jsonString == null) return [];
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => FarmerCropListing.fromJson(Map<String, dynamic>.from(json as Map))).toList();
  }

  Future<void> _updateCropListingStatus(String id, String status) async {
    final listings = await getCropListings();
    final index = listings.indexWhere((l) => l.id == id);
    if (index != -1) {
      final updated = FarmerCropListing(
        id: listings[index].id,
        farmerName: listings[index].farmerName,
        crop: listings[index].crop,
        quantityKg: listings[index].quantityKg,
        location: listings[index].location,
        expectedPricePerKg: listings[index].expectedPricePerKg,
        qualityGrade: listings[index].qualityGrade,
        harvestDate: listings[index].harvestDate,
        needsTransport: listings[index].needsTransport,
        status: status,
        createdAt: listings[index].createdAt,
      );
      listings[index] = updated;
      await _saveListings(listings);
    }
  }

  Future<void> _updateNegotiatedPrice(String id, double negotiatedPrice) async {
    await _updateCropListingStatus(id, 'negotiated');
  }

  Future<void> _clearListings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_listingsKey);
  }

  Future<void> _saveListings(List<FarmerCropListing> listings) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = listings.map((l) => l.toJson()).toList();
    await prefs.setString(_listingsKey, jsonEncode(jsonList));
  }
}

