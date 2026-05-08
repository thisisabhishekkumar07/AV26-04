class FarmerProduceRequest {
  final String farmerName;
  final String crop;
  final int quantity;
  final String location;
  final DateTime harvestDate;
  final String? imagePath;

  FarmerProduceRequest({
    required this.farmerName,
    required this.crop,
    required this.quantity,
    required this.location,
    required this.harvestDate,
    this.imagePath,
  });
}
