class ChatSessionContext {
  String? selectedCrop;
  String? selectedCropId;
  int? selectedQuantityKg;
  String? selectedLocation;
  String? selectedQualityGrade;
  double? selectedExpectedPrice;
  String lastIntent;
  String lastAgent;
  double? lastMarketPricePerKg;
  double? lastSuggestedPricePerKg;
  double? lastMinimumAcceptablePrice;
  double? lastPremiumCounterPrice;
  double? lastCounterOfferPrice;
  String? lastBestMarket;
  String? lastBestDistrict;
  String? lastQuery;
  int negotiationRound;
  bool awaitingCropSelection;
  bool awaitingSellConfirmation;
  String? pendingActionType;
  DateTime? lastSellRequestTime;
  Map<String, dynamic> lastMarketData;

  ChatSessionContext({
    this.selectedCrop,
    this.selectedCropId,
    this.selectedQuantityKg,
    this.selectedLocation,
    this.selectedQualityGrade,
    this.selectedExpectedPrice,
    this.lastIntent = 'GENERAL_INTENT',
    this.lastAgent = 'General Assistant',
    this.lastMarketPricePerKg,
    this.lastSuggestedPricePerKg,
    this.lastMinimumAcceptablePrice,
    this.lastPremiumCounterPrice,
    this.lastCounterOfferPrice,
    this.lastBestMarket,
    this.lastBestDistrict,
    this.lastQuery,
    this.negotiationRound = 0,
    this.awaitingCropSelection = false,
    this.awaitingSellConfirmation = false,
    this.pendingActionType,
    this.lastSellRequestTime,
    this.lastMarketData = const {},
  });

  void updateWithCrop(String crop, int? quantity, String? location, {
    String? id,
    String? qualityGrade,
    double? expectedPrice,
  }) {
    selectedCrop = crop;
    if (id != null) selectedCropId = id;
    if (quantity != null) selectedQuantityKg = quantity;
    if (location != null) selectedLocation = location;
    if (qualityGrade != null) selectedQualityGrade = qualityGrade;
    if (expectedPrice != null) selectedExpectedPrice = expectedPrice;
    awaitingCropSelection = false;
  }

  void resetNegotiation() {
    negotiationRound = 0;
    lastCounterOfferPrice = null;
  }

  void incrementNegotiationRound() {
    negotiationRound++;
  }

  void clearContext() {
    selectedCrop = null;
    selectedCropId = null;
    selectedQuantityKg = null;
    selectedQualityGrade = null;
    selectedExpectedPrice = null;
    lastIntent = 'GENERAL_INTENT';
    lastAgent = 'General Assistant';
    lastMarketPricePerKg = null;
    lastSuggestedPricePerKg = null;
    lastMinimumAcceptablePrice = null;
    lastPremiumCounterPrice = null;
    lastCounterOfferPrice = null;
    lastBestMarket = null;
    lastBestDistrict = null;
    awaitingCropSelection = false;
    awaitingSellConfirmation = false;
    pendingActionType = null;
    negotiationRound = 0;
  }
}
