class MicroCoopMember {
  final String id;
  final String farmerName;
  final String crop;
  final double quantityKg;
  final String location;
  final String qualityGrade;
  final String consentStatus; // 'pending', 'accepted', 'declined'
  final double expectedPricePerKg;
  final String? phone;
  final double contributionPercent;

  MicroCoopMember({
    required this.id,
    required this.farmerName,
    required this.crop,
    required this.quantityKg,
    required this.location,
    required this.qualityGrade,
    required this.consentStatus,
    required this.expectedPricePerKg,
    this.phone,
    required this.contributionPercent,
  });

  factory MicroCoopMember.fromJson(Map<String, dynamic> json) {
    return MicroCoopMember(
      id: json['id'],
      farmerName: json['farmerName'],
      crop: json['crop'],
      quantityKg: json['quantityKg'],
      location: json['location'],
      qualityGrade: json['qualityGrade'],
      consentStatus: json['consentStatus'],
      expectedPricePerKg: json['expectedPricePerKg'],
      phone: json['phone'],
      contributionPercent: json['contributionPercent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmerName': farmerName,
      'crop': crop,
      'quantityKg': quantityKg,
      'location': location,
      'qualityGrade': qualityGrade,
      'consentStatus': consentStatus,
      'expectedPricePerKg': expectedPricePerKg,
      'phone': phone,
      'contributionPercent': contributionPercent,
    };
  }
}