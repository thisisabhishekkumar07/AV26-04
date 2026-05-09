class LaborResource {
  final String id;
  final String name;
  final String location;
  final String skillType; // 'harvesting', 'loading', 'packing', 'transport_helper'
  final DateTime availableDate;
  final double ratePerDay;
  final String? phone;
  final double rating;

  LaborResource({
    required this.id,
    required this.name,
    required this.location,
    required this.skillType,
    required this.availableDate,
    required this.ratePerDay,
    this.phone,
    required this.rating,
  });

  factory LaborResource.fromJson(Map<String, dynamic> json) {
    return LaborResource(
      id: json['id'],
      name: json['name'],
      location: json['location'],
      skillType: json['skillType'],
      availableDate: DateTime.parse(json['availableDate']),
      ratePerDay: json['ratePerDay'],
      phone: json['phone'],
      rating: json['rating'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'skillType': skillType,
      'availableDate': availableDate.toIso8601String(),
      'ratePerDay': ratePerDay,
      'phone': phone,
      'rating': rating,
    };
  }
}