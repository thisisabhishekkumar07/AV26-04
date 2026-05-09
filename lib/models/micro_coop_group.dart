import 'micro_coop_member.dart';

class MicroCoopGroup {
  final String id;
  final String groupName;
  final String crop;
  final String location;
  final List<MicroCoopMember> members;
  final double totalQuantityKg;
  final String targetBuyerType; // 'restaurant', 'wholesaler', 'exporter', 'mandi'
  final double suggestedPricePerKg;
  final double expectedPriceImprovementPercent;
  final double transportSavingPercent;
  final String status; // 'suggested', 'forming', 'active', 'sold'
  final DateTime createdAt;
  final bool isDemoData;

  MicroCoopGroup({
    required this.id,
    required this.groupName,
    required this.crop,
    required this.location,
    required this.members,
    required this.totalQuantityKg,
    required this.targetBuyerType,
    required this.suggestedPricePerKg,
    required this.expectedPriceImprovementPercent,
    required this.transportSavingPercent,
    required this.status,
    required this.createdAt,
    this.isDemoData = false,
  });

  factory MicroCoopGroup.fromJson(Map<String, dynamic> json) {
    return MicroCoopGroup(
      id: json['id'],
      groupName: json['groupName'],
      crop: json['crop'],
      location: json['location'],
      members: (json['members'] as List).map((m) => MicroCoopMember.fromJson(m)).toList(),
      totalQuantityKg: json['totalQuantityKg'],
      targetBuyerType: json['targetBuyerType'],
      suggestedPricePerKg: json['suggestedPricePerKg'],
      expectedPriceImprovementPercent: json['expectedPriceImprovementPercent'],
      transportSavingPercent: json['transportSavingPercent'],
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      isDemoData: json['isDemoData'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupName': groupName,
      'crop': crop,
      'location': location,
      'members': members.map((m) => m.toJson()).toList(),
      'totalQuantityKg': totalQuantityKg,
      'targetBuyerType': targetBuyerType,
      'suggestedPricePerKg': suggestedPricePerKg,
      'expectedPriceImprovementPercent': expectedPriceImprovementPercent,
      'transportSavingPercent': transportSavingPercent,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'isDemoData': isDemoData,
    };
  }
}