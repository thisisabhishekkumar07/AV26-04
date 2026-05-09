import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/agent_result.dart';
import '../models/farmer_produce_request.dart';
import '../models/farmer_crop_listing.dart';
import '../models/micro_coop_group.dart';
import '../models/micro_coop_member.dart';
import '../services/farmer_crop_storage_service.dart';

class MicroCoopAgentService {
  static const String _groupsKey = 'micro_coop_groups';

  Future<List<MicroCoopGroup>> discoverGroups() async {
    final cropListings = await FarmerCropStorageService.getCropListings();

    // Group by crop and location
    Map<String, List<FarmerCropListing>> grouped = {};
    for (var listing in cropListings) {
      if (listing.status == 'open_for_selling') {
        String key = '${listing.crop}_${listing.location}';
        grouped.putIfAbsent(key, () => []).add(listing);
      }
    }

    List<MicroCoopGroup> groups = [];

    // Create groups for combinations with at least 2 farmers
    for (var entry in grouped.entries) {
      if (entry.value.length >= 2) {
        MicroCoopGroup group = _createGroupFromListings(entry.value);
        groups.add(group);
      }
    }

    // If no real groups, add demo groups
    if (groups.isEmpty) {
      groups.addAll(_getDemoGroups());
    }

    return groups;
  }

  static Future<AgentResult> runCoopAnalysis(FarmerProduceRequest request) async {
    final service = MicroCoopAgentService();
    final groups = await service.discoverGroups();
    final group = groups.firstWhere(
      (g) => g.crop == request.crop && g.location == request.location,
      orElse: () => groups.isNotEmpty
          ? groups.first
          : MicroCoopGroup(
              id: 'demo_${request.crop}_${request.location}',
              groupName: '${request.crop} Group',
              crop: request.crop,
              location: request.location,
              members: [],
              totalQuantityKg: request.quantity.toDouble(),
              targetBuyerType: 'wholesaler',
              suggestedPricePerKg: 0.0,
              expectedPriceImprovementPercent: 0.0,
              transportSavingPercent: 0.0,
              status: 'suggested',
              createdAt: DateTime.now(),
              isDemoData: true,
            ),
    );

    return AgentResult(
      agentName: 'Micro-Cooperative Agent',
      status: 'completed',
      summary: 'Micro-cooperative group analysis completed.',
      insights: [
        'Discovered ${groups.length} cooperative groups for ${request.crop}.',
        if (group.members.isNotEmpty) '${group.members.length} group members available in ${group.location}.',
      ],
      data: {
        'groupId': group.id,
        'groupName': group.groupName,
        'location': group.location,
        'totalQuantityKg': group.totalQuantityKg,
        'suggestedPricePerKg': group.suggestedPricePerKg,
      },
    );
  }

  MicroCoopGroup suggestGroupForCrop(String crop, String location) {
    // This would be called when user specifies crop/location
    // For now, return a demo group or create from available listings
    return _getDemoGroups().firstWhere(
      (g) => g.crop == crop && g.location == location,
      orElse: () => _getDemoGroups().first,
    );
  }

  double calculateContributionPercent(double memberQty, double totalQty) {
    return (memberQty / totalQty) * 100;
  }

  Map<String, double> calculateProfitDistribution({
    required MicroCoopGroup group,
    required double finalPricePerKg,
    required double transportCost,
  }) {
    double totalRevenue = group.totalQuantityKg * finalPricePerKg;
    double netRevenue = totalRevenue - transportCost;

    Map<String, double> distribution = {};
    for (var member in group.members) {
      double share = netRevenue * (member.contributionPercent / 100);
      distribution[member.farmerName] = share;
    }

    return {
      'totalRevenue': totalRevenue,
      'netRevenue': netRevenue,
      ...distribution,
    };
  }

  Future<void> createGroup(MicroCoopGroup group) async {
    final groups = await getSavedGroups();
    groups.add(group);
    await _saveGroups(groups);
  }

  Future<void> updateConsent(String groupId, String memberId, String status) async {
    final groups = await getSavedGroups();
    for (var i = 0; i < groups.length; i++) {
      if (groups[i].id == groupId) {
        final updatedMembers = groups[i].members.map((member) {
          if (member.id == memberId) {
            return MicroCoopMember(
              id: member.id,
              farmerName: member.farmerName,
              crop: member.crop,
              quantityKg: member.quantityKg,
              location: member.location,
              qualityGrade: member.qualityGrade,
              consentStatus: status,
              expectedPricePerKg: member.expectedPricePerKg,
              phone: member.phone,
              contributionPercent: member.contributionPercent,
            );
          }
          return member;
        }).toList();

        groups[i] = MicroCoopGroup(
          id: groups[i].id,
          groupName: groups[i].groupName,
          crop: groups[i].crop,
          location: groups[i].location,
          members: updatedMembers,
          totalQuantityKg: groups[i].totalQuantityKg,
          targetBuyerType: groups[i].targetBuyerType,
          suggestedPricePerKg: groups[i].suggestedPricePerKg,
          expectedPriceImprovementPercent: groups[i].expectedPriceImprovementPercent,
          transportSavingPercent: groups[i].transportSavingPercent,
          status: groups[i].status,
          createdAt: groups[i].createdAt,
          isDemoData: groups[i].isDemoData,
        );
        break;
      }
    }
    await _saveGroups(groups);
  }

  Future<List<MicroCoopGroup>> getSavedGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final groupsJson = prefs.getString(_groupsKey);

    if (groupsJson != null) {
      final List<dynamic> data = json.decode(groupsJson);
      return data.map((json) => MicroCoopGroup.fromJson(json)).toList();
    }

    return [];
  }

  Future<void> _saveGroups(List<MicroCoopGroup> groups) async {
    final prefs = await SharedPreferences.getInstance();
    final data = groups.map((g) => g.toJson()).toList();
    await prefs.setString(_groupsKey, json.encode(data));
  }

  MicroCoopGroup _createGroupFromListings(List<FarmerCropListing> listings) {
    String crop = listings.first.crop;
    String location = listings.first.location;
    double totalQty = listings.fold(0, (sum, l) => sum + l.quantityKg);

    List<MicroCoopMember> members = listings.map((l) => MicroCoopMember(
      id: l.id,
      farmerName: l.farmerName,
      crop: l.crop,
      quantityKg: l.quantityKg,
      location: l.location,
      qualityGrade: l.qualityGrade,
      consentStatus: 'pending',
      expectedPricePerKg: l.expectedPricePerKg,
      contributionPercent: calculateContributionPercent(l.quantityKg, totalQty),
    )).toList();

    double priceImprovement = totalQty > 10000 ? 18.0 : totalQty > 5000 ? 12.0 : 7.0;
    double transportSaving = totalQty > 5000 ? 25.0 : 15.0;

    return MicroCoopGroup(
      id: 'group_${crop}_${location}_${DateTime.now().millisecondsSinceEpoch}',
      groupName: '${crop} Group - ${location}',
      crop: crop,
      location: location,
      members: members,
      totalQuantityKg: totalQty,
      targetBuyerType: totalQty > 5000 ? 'exporter' : 'wholesaler',
      suggestedPricePerKg: listings.first.expectedPricePerKg * (1 + priceImprovement / 100),
      expectedPriceImprovementPercent: priceImprovement,
      transportSavingPercent: transportSaving,
      status: 'suggested',
      createdAt: DateTime.now(),
      isDemoData: false,
    );
  }

  List<MicroCoopGroup> _getDemoGroups() {
    return [
      MicroCoopGroup(
        id: 'demo_maize_bihar',
        groupName: 'Maize Collective - Bihar',
        crop: 'Maize',
        location: 'Bihar',
        members: [
          MicroCoopMember(
            id: '1',
            farmerName: 'Rajnish Kumar',
            crop: 'Maize',
            quantityKg: 4000,
            location: 'Bihar',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 25.0,
            contributionPercent: 32.0,
          ),
          MicroCoopMember(
            id: '2',
            farmerName: 'Ramesh Yadav',
            crop: 'Maize',
            quantityKg: 3000,
            location: 'Bihar',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 25.0,
            contributionPercent: 24.0,
          ),
          MicroCoopMember(
            id: '3',
            farmerName: 'Suresh Prasad',
            crop: 'Maize',
            quantityKg: 2500,
            location: 'Bihar',
            qualityGrade: 'Grade B',
            consentStatus: 'pending',
            expectedPricePerKg: 24.0,
            contributionPercent: 20.0,
          ),
          MicroCoopMember(
            id: '4',
            farmerName: 'Meena Devi',
            crop: 'Maize',
            quantityKg: 3500,
            location: 'Bihar',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 25.0,
            contributionPercent: 28.0,
          ),
        ],
        totalQuantityKg: 13000,
        targetBuyerType: 'exporter',
        suggestedPricePerKg: 29.25,
        expectedPriceImprovementPercent: 18.0,
        transportSavingPercent: 25.0,
        status: 'suggested',
        createdAt: DateTime.now(),
        isDemoData: true,
      ),
      MicroCoopGroup(
        id: 'demo_tomato_up',
        groupName: 'Tomato Group - Uttar Pradesh',
        crop: 'Tomato',
        location: 'Uttar Pradesh',
        members: [
          MicroCoopMember(
            id: '5',
            farmerName: 'Amit Singh',
            crop: 'Tomato',
            quantityKg: 250,
            location: 'Uttar Pradesh',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 15.0,
            contributionPercent: 25.0,
          ),
          MicroCoopMember(
            id: '6',
            farmerName: 'Kavita Devi',
            crop: 'Tomato',
            quantityKg: 300,
            location: 'Uttar Pradesh',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 15.0,
            contributionPercent: 30.0,
          ),
          MicroCoopMember(
            id: '7',
            farmerName: 'Mohan Lal',
            crop: 'Tomato',
            quantityKg: 450,
            location: 'Uttar Pradesh',
            qualityGrade: 'Grade B',
            consentStatus: 'pending',
            expectedPricePerKg: 14.0,
            contributionPercent: 45.0,
          ),
        ],
        totalQuantityKg: 1000,
        targetBuyerType: 'wholesaler',
        suggestedPricePerKg: 16.05,
        expectedPriceImprovementPercent: 7.0,
        transportSavingPercent: 15.0,
        status: 'suggested',
        createdAt: DateTime.now(),
        isDemoData: true,
      ),
      MicroCoopGroup(
        id: 'demo_wheat_punjab',
        groupName: 'Wheat Collective - Punjab',
        crop: 'Wheat',
        location: 'Punjab',
        members: [
          MicroCoopMember(
            id: '8',
            farmerName: 'Harpreet Singh',
            crop: 'Wheat',
            quantityKg: 5000,
            location: 'Punjab',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 20.0,
            contributionPercent: 55.6,
          ),
          MicroCoopMember(
            id: '9',
            farmerName: 'Gurpreet Kaur',
            crop: 'Wheat',
            quantityKg: 4000,
            location: 'Punjab',
            qualityGrade: 'Grade A',
            consentStatus: 'pending',
            expectedPricePerKg: 20.0,
            contributionPercent: 44.4,
          ),
        ],
        totalQuantityKg: 9000,
        targetBuyerType: 'exporter',
        suggestedPricePerKg: 22.4,
        expectedPriceImprovementPercent: 12.0,
        transportSavingPercent: 25.0,
        status: 'suggested',
        createdAt: DateTime.now(),
        isDemoData: true,
      ),
    ];
  }
}
