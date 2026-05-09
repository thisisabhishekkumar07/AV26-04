import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/labor_resource.dart';

class LaborResourceService {
  static const String _laborResourcesKey = 'labor_resources';

  Future<List<LaborResource>> getLaborResources({
    String? skillType,
    String? location,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final resourcesJson = prefs.getString(_laborResourcesKey);

    List<LaborResource> resources = [];
    if (resourcesJson != null) {
      final List<dynamic> data = json.decode(resourcesJson);
      resources = data.map((json) => LaborResource.fromJson(json)).toList();
    } else {
      // Fallback demo data
      resources = _getDemoLaborResources();
      await _saveLaborResources(resources);
    }

    // Filter by skillType and location if provided
    if (skillType != null) {
      resources = resources.where((r) => r.skillType == skillType).toList();
    }
    if (location != null) {
      resources = resources.where((r) => r.location.contains(location)).toList();
    }

    return resources;
  }

  Future<void> addLaborResource(LaborResource resource) async {
    final resources = await getLaborResources();
    resources.add(resource);
    await _saveLaborResources(resources);
  }

  Future<void> _saveLaborResources(List<LaborResource> resources) async {
    final prefs = await SharedPreferences.getInstance();
    final data = resources.map((r) => r.toJson()).toList();
    await prefs.setString(_laborResourcesKey, json.encode(data));
  }

  List<LaborResource> _getDemoLaborResources() {
    return [
      LaborResource(
        id: '1',
        name: 'Ramu Singh',
        location: 'Bihar',
        skillType: 'harvesting',
        availableDate: DateTime.now().add(const Duration(days: 1)),
        ratePerDay: 500.0,
        phone: '+91 9876543210',
        rating: 4.5,
      ),
      LaborResource(
        id: '2',
        name: 'Sita Devi',
        location: 'Uttar Pradesh',
        skillType: 'packing',
        availableDate: DateTime.now().add(const Duration(days: 2)),
        ratePerDay: 400.0,
        phone: '+91 9876543211',
        rating: 4.2,
      ),
      LaborResource(
        id: '3',
        name: 'Mohan Lal',
        location: 'Punjab',
        skillType: 'loading',
        availableDate: DateTime.now().add(const Duration(days: 3)),
        ratePerDay: 600.0,
        phone: '+91 9876543212',
        rating: 4.8,
      ),
      LaborResource(
        id: '4',
        name: 'Geeta Sharma',
        location: 'Bihar',
        skillType: 'transport_helper',
        availableDate: DateTime.now().add(const Duration(days: 1)),
        ratePerDay: 450.0,
        phone: '+91 9876543213',
        rating: 4.3,
      ),
      LaborResource(
        id: '5',
        name: 'Rajesh Kumar',
        location: 'Uttar Pradesh',
        skillType: 'harvesting',
        availableDate: DateTime.now().add(const Duration(days: 2)),
        ratePerDay: 550.0,
        phone: '+91 9876543214',
        rating: 4.6,
      ),
    ];
  }
}