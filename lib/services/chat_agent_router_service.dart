import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_agent_response.dart';
import '../models/chat_session_context.dart';
import '../models/buyer_match.dart';
import '../services/farmer_crop_storage_service.dart';
import '../services/buyer_match_service.dart';
import '../services/micro_coop_agent_service.dart';
import '../services/labor_resource_service.dart';
import 'market_price_service.dart';

class ChatAgentRouterService {
  late ChatSessionContext _context = ChatSessionContext();
  ChatSessionContext get context => _context;

  void resetContext() => _context = ChatSessionContext();
  void updateContext(ChatSessionContext ctx) => _context = ctx;

  Future<ChatAgentResponse> processQuery(String query) async {
    final q = query.toLowerCase().trim();

    // If awaiting crop selection, try to extract crop from query
    if (_context.awaitingCropSelection) {
      final crop = _extractCropFromQuery(q);
      if (crop != null) {
        _context.updateWithCrop(crop, null, null);
        await SharedPreferences.getInstance()
            .then((p) => p.setString('lastSelectedCrop', crop));
        return await _handleIntentWithContext(_context.lastIntent);
      }
    }

    final intent = _detectIntent(q);
    _context.lastIntent = intent;
    return await _handleIntentWithContext(intent);
  }

  Future<ChatAgentResponse> _handleIntentWithContext(String intent) async {
    switch (intent) {
      case 'SELL_INTENT':      return await _handleSellIntent();
      case 'NEGOTIATION_INTENT': return await _handleNegotiationIntent();
      case 'BUYER_INTENT':     return await _handleBuyerIntent();
      case 'TRANSPORT_INTENT': return _handleTransportIntent();
      case 'SUBSIDY_INTENT':   return _handleSubsidyIntent();
      case 'QUALITY_INTENT':   return await _handleQualityIntent();
      case 'MICRO_COOP_INTENT':return await _handleMicroCoopIntent();
      case 'COMMUNITY_INTENT': return await _handleCommunityIntent();
      case 'NEWSLETTER_INTENT':return _handleNewsletterIntent();
      default:                 return _handleGeneralIntent();
    }
  }

  String _detectIntent(String q) {
    if (q.contains('sell') || q.contains('bech') || q.contains('best price') || q.contains('where should i sell')) return 'SELL_INTENT';
    if (q.contains('negotiat') || q.contains('bargain') || q.contains('higher') || q.contains('zyada') || q.contains('better rate') || q.contains('counter')) return 'NEGOTIATION_INTENT';
    if (q.contains('show buyer') || q.contains('buyer') || q.contains('who will buy')) return 'BUYER_INTENT';
    if (q.contains('transport') || q.contains('gaadi') || q.contains('vehicle') || q.contains('truck')) return 'TRANSPORT_INTENT';
    if (q.contains('subsidy') || q.contains('scheme') || q.contains('government') || q.contains('pm kisan') || q.contains('kcc')) return 'SUBSIDY_INTENT';
    if (q.contains('spot') || q.contains('disease') || q.contains('fungus') || q.contains('pesticide') || q.contains('yellow') || q.contains('insect') || q.contains('health') || q.contains('leaves')) return 'QUALITY_INTENT';
    if (q.contains('cooperat') || q.contains('coop') || q.contains('together') || q.contains('group') || q.contains('nearby farmer') || q.contains('collective') || q.contains('harvesters') || q.contains('labor')) return 'MICRO_COOP_INTENT';
    if (q.contains('donat') || q.contains('orphan') || q.contains('surplus') || q.contains('waste') || q.contains('community')) return 'COMMUNITY_INTENT';
    if (q.contains('advice') || q.contains('today') || q.contains('weather') || q.contains('update') || q.contains('newsletter')) return 'NEWSLETTER_INTENT';
    return 'GENERAL_INTENT';
  }

  // ── SELL ──────────────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleSellIntent() async {
    // First, check if crop is selected
    if (_context.selectedCrop == null || _context.selectedCrop!.isEmpty) {
      // Fetch saved farmer crops
      final listings = await FarmerCropStorageService.getCropListings();
      if (listings.isEmpty) {
        // No saved crops, show upload option
        return ChatAgentResponse(
          intent: 'SELL_INTENT',
          agentName: 'Scout Agent',
          title: 'Sell Your Crop',
          message: 'No saved crop listings found. Upload produce first or select a crop manually.',
          summary: 'No crops',
          data: {},
          actionButtons: ['Upload Produce', 'Select Crop Manually'],
          needsConfirmation: false,
        );
      } else if (listings.length == 1) {
        // One crop, ask to continue
        final crop = listings.first;
        return ChatAgentResponse(
          intent: 'SELL_INTENT',
          agentName: 'Scout Agent',
          title: 'Confirm Crop',
          message: 'I found ${crop.crop}, ${crop.quantityKg} kg in ${crop.location}. Continue with this crop?',
          summary: 'One crop found',
          data: {'crop': crop.crop, 'quantity': crop.quantityKg, 'location': crop.location, 'quality': crop.qualityGrade, 'listingId': crop.id},
          actionButtons: ['Yes, Continue', 'Select Different Crop'],
          needsConfirmation: true,
        );
      } else {
        // Multiple crops, show selection
        return await _showCropSelection();
      }
    }

    // Crop is selected, proceed with sell strategy
    _context.lastAgent = 'Scout Agent + Negotiator Agent';
    _context.lastIntent = 'SELL_INTENT';
    try {
      final loc = _context.selectedLocation ?? 'Uttar Pradesh';
      final prices = await MarketPriceService.fetchPrices(commodity: _context.selectedCrop!, state: loc);
      if (prices.isEmpty) throw Exception('No prices');
      final best = prices.reduce((a, b) => a.modalPrice > b.modalPrice ? a : b);
      final mkt = best.modalPrice / 100;
      final sug = mkt * 1.02;
      final min = mkt * 0.95;
      final pre = mkt * 1.08;
      _context
        ..lastMarketPricePerKg = mkt
        ..lastSuggestedPricePerKg = sug
        ..lastMinimumAcceptablePrice = min
        ..lastPremiumCounterPrice = pre
        ..lastBestMarket = best.market
        ..lastBestDistrict = best.district
        ..lastCounterOfferPrice = sug
        ..lastMarketData = best.toJson();

      final grade = _context.selectedQualityGrade ?? 'Grade A';
      final isGradeA = grade.toUpperCase().contains('A');
      final bonus = isGradeA ? ' Grade A quality gives you slight premium advantage.' : '';

      return ChatAgentResponse(
        intent: 'SELL_INTENT',
        agentName: 'Scout Agent + Negotiator Agent',
        title: 'AI Selling Strategy',
        message: '🎯 Live mandi data fetched!$bonus',
        summary: 'Sell context ready',
        cardType: 'sell',
        data: {'crop': _context.selectedCrop},
        structuredCard: {
          'Crop': _context.selectedCrop,
          'Quantity': _context.selectedQuantityKg != null ? '${_context.selectedQuantityKg} kg' : '—',
          'Location': _context.selectedLocation ?? '—',
          'Quality': grade,
          'Best Mandi': '${best.market}, ${best.district}',
          'Live Mandi Price': '₹${mkt.toStringAsFixed(2)}/kg',
          'Suggested Price': '₹${sug.toStringAsFixed(2)}/kg',
          'Minimum Acceptable': '₹${min.toStringAsFixed(2)}/kg',
          'Counter Offer': '₹${pre.toStringAsFixed(2)}/kg',
          'Confidence': 'High — sell within 24–48 hrs',
        },
        actionButtons: ['Show Buyers', 'Negotiate Higher', 'Create Sell Request', 'View Markets'],
        needsConfirmation: true,
        confirmationType: 'SELL',
      );
    } catch (_) {
      return ChatAgentResponse(
        intent: 'SELL_INTENT',
        agentName: 'Scout Agent',
        title: 'Market Data',
        message: 'Live mandi data unavailable. I can still prepare a negotiation strategy or you can retry.',
        summary: 'API error',
        data: {'crop': _context.selectedCrop},
        actionButtons: ['Retry Market Price', 'Continue Without Live Price', 'Change Crop'],
        needsConfirmation: false,
      );
    }
  }

  // ── CROP SELECTION ────────────────────────────────────────────────
  Future<ChatAgentResponse> _showCropSelection({String prefix = 'Please select a crop to continue.'}) async {
    final listings = await FarmerCropStorageService.getCropListings();
    if (listings.isEmpty) {
      return ChatAgentResponse(
        intent: 'GENERAL_INTENT',
        agentName: 'Scout Agent',
        title: 'Select Crop',
        message: '$prefix No saved crop listings found. Upload produce first.',
        summary: 'No crops',
        data: {},
        actionButtons: ['Upload Produce'],
        needsConfirmation: false,
      );
    }

    final options = listings.map((l) => {
      'id': l.id,
      'name': l.crop,
      'emoji': _getCropEmoji(l.crop),
      'quantity': '${l.quantityKg.toStringAsFixed(0)} kg',
      'location': l.location,
      'grade': l.qualityGrade,
    }).toList();

    _context.awaitingCropSelection = true;
    return ChatAgentResponse(
      intent: 'GENERAL_INTENT',
      agentName: 'Scout Agent',
      title: 'Select Your Crop',
      message: '$prefix Choose from your saved listings:',
      summary: 'Crop selection',
      data: {},
      cropOptions: options,
      actionButtons: [],
      needsConfirmation: false,
    );
  }

  String _getCropEmoji(String crop) {
    final emojis = {
      'Tomato': '🍅',
      'Potato': '🥔',
      'Onion': '🧅',
      'Wheat': '🌾',
      'Rice': '🍚',
      'Maize': '🌽',
      'Cabbage': '🥬',
      'Soybean': '🫘',
      'Carrot': '🥕',
      'Chilli': '🌶️',
      'Brinjal': '🍆',
      'Cucumber': '🥒',
    };
    return emojis[crop] ?? '🌱';
  }

  // ── NEGOTIATION ───────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleNegotiationIntent() async {
    if (_context.lastMarketPricePerKg == null || _context.selectedCrop == null) {
      return await _showCropSelection(prefix: 'To negotiate, I first need to know which crop you want to sell.');
    }
    _context.lastAgent = 'Negotiator Agent';
    _context.lastIntent = 'NEGOTIATION_INTENT';
    _context.incrementNegotiationRound();

    final base = _context.lastSuggestedPricePerKg ?? _context.lastMarketPricePerKg! * 1.02;
    double counter;
    String confidence;
    if (_context.negotiationRound == 1) {
      counter = base * 1.05; confidence = 'High';
    } else if (_context.negotiationRound == 2) {
      counter = base * 1.08; confidence = 'High';
    } else {
      counter = base * 1.10; confidence = 'Medium — buyer may decline higher';
    }
    _context.lastCounterOfferPrice = counter;

    final qty = _context.selectedQuantityKg;
    final grade = _context.selectedQualityGrade ?? 'Grade A';
    final template =
        'Dear Buyer,\n\nCurrent mandi rate for ${_context.selectedCrop} is approx ₹${_context.lastMarketPricePerKg!.toStringAsFixed(2)}/kg. '
        'My crop is fresh, $grade${qty != null ? ", quantity $qty kg" : ""}. '
        'I am expecting ₹${counter.toStringAsFixed(2)}/kg. '
        'Please confirm pickup and payment terms.\n\nThank you.';

    return ChatAgentResponse(
      intent: 'NEGOTIATION_INTENT',
      agentName: 'Negotiator Agent',
      title: 'Counter-offer Draft (Round ${_context.negotiationRound})',
      message: '⚖️ Negotiator Agent analyzed mandi trend, quantity, and quality.',
      summary: 'Round ${_context.negotiationRound}',
      cardType: 'negotiation',
      data: {'crop': _context.selectedCrop, 'counterPrice': counter},
      structuredCard: {
        'Crop': _context.selectedCrop,
        'Live Market Price': '₹${_context.lastMarketPricePerKg!.toStringAsFixed(2)}/kg',
        'Previous Suggested': '₹${base.toStringAsFixed(2)}/kg',
        'New Counter-offer': '₹${counter.toStringAsFixed(2)}/kg',
        'Minimum Acceptable': '₹${_context.lastMinimumAcceptablePrice!.toStringAsFixed(2)}/kg',
        'Confidence': confidence,
        'Reason': 'Quantity${qty != null ? " ($qty kg)" : ""} and mandi trend support this ask.',
      },
      negotiationTemplate: template,
      actionButtons: ['Copy Message', 'Show Buyers at This Rate', 'Negotiate Again', 'Create Sell Request'],
      needsConfirmation: true,
    );
  }

  // ── BUYER MATCHES ─────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleBuyerIntent() async {
    if (_context.selectedCrop == null) {
      _context.awaitingCropSelection = true;
      _context.lastIntent = 'BUYER_INTENT';
      return ChatAgentResponse(
        intent: 'BUYER_INTENT',
        agentName: 'Negotiator Agent',
        title: 'Find Buyers',
        message: 'Please select a crop first to find matching buyers.',
        summary: 'Awaiting crop',
        data: {},
        actionButtons: [],
        needsConfirmation: false,
        cropOptions: _defaultCropOptions(),
      );
    }
    _context.lastAgent = 'Negotiator Agent';
    _context.lastIntent = 'BUYER_INTENT';
    final price = _context.lastCounterOfferPrice ?? _context.lastSuggestedPricePerKg ?? 20.0;
    final service = BuyerMatchService();
    final buyers = await service.findBuyerMatches(
      crop: _context.selectedCrop!,
      location: _context.selectedLocation ?? 'Uttar Pradesh',
      quantityKg: _context.selectedQuantityKg?.toDouble() ?? 100.0,
      negotiatedPricePerKg: price,
    );
    return ChatAgentResponse(
      intent: 'BUYER_INTENT',
      agentName: 'Negotiator Agent',
      title: 'Matched Buyer Candidates',
      message: '🛒 Found ${buyers.length} buyer candidates near your counter-offer of ₹${price.toStringAsFixed(2)}/kg.\n\n⚠️ Prototype note: AI-generated matches. Pending buyer confirmation.',
      summary: 'Buyers matched',
      cardType: 'buyers',
      data: {'crop': _context.selectedCrop, 'targetPrice': price},
      actionButtons: [],
      needsConfirmation: false,
      buyerMatches: buyers,
    );
  }

  // ── TRANSPORT ─────────────────────────────────────────────────────
  ChatAgentResponse _handleTransportIntent() {
    _context.lastAgent = 'Logistics Agent';
    _context.lastIntent = 'TRANSPORT_INTENT';
    final crop = _context.selectedCrop;
    final qty = _context.selectedQuantityKg;
    final cropInfo = crop != null ? ' for $crop${qty != null ? " ($qty kg)" : ""}' : '';
    return ChatAgentResponse(
      intent: 'TRANSPORT_INTENT',
      agentName: 'Logistics Agent',
      title: 'Transport Options$cropInfo',
      message: '🚛 Best transport options found$cropInfo:',
      summary: 'Transport options',
      cardType: 'transport',
      data: {'crop': crop, 'quantity': qty},
      structuredCard: {
        'Auto Tempo': '0.5–1 ton | ₹400–600 | 1–2 hrs | Best for small qty',
        'Tractor Trolley (Recommended)': '2–3 ton | ₹800–1200 | 2–4 hrs | Best local',
        'Mini Truck': '5 ton | ₹2000–3000 | 6–8 hrs | Medium distance',
        'Pickup Van': '1–2 ton | ₹1200–1800 | 4–6 hrs | Faster delivery',
      },
      actionButtons: ['Book Transport', 'Compare Again', 'Use for Selected Crop'],
      needsConfirmation: false,
    );
  }

  // ── QUALITY ───────────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleQualityIntent() async {
    _context.lastAgent = 'Quality & Verification Agent';
    _context.lastIntent = 'QUALITY_INTENT';
    if (_context.selectedCrop == null) {
      return await _showCropSelection(prefix: 'Which crop has this issue?');
    }
    final crop = _context.selectedCrop!;
    return ChatAgentResponse(
      intent: 'QUALITY_INTENT',
      agentName: 'Quality & Verification Agent',
      title: 'Crop Health Assessment',
      message: '🌱 For $crop leaves with spots/symptoms you described:',
      summary: 'Health advice',
      cardType: 'quality',
      data: {'crop': crop},
      structuredCard: {
        'Possible Causes': 'Fungal infection, pest attack, nutritional deficiency, overwatering',
        'Safe Step 1': 'Remove affected leaves to prevent spread',
        'Safe Step 2': 'Ensure 6+ hours of sunlight daily',
        'Safe Step 3': 'Improve air circulation in canopy',
        'Safe Step 4': 'Avoid wetting leaves while watering',
        'Safe Step 5': 'Check soil moisture before watering',
        'Do NOT': 'Use unknown chemicals or mix pesticides without KVK guidance',
        'Next Step': 'Upload a clear photo for expert diagnosis',
      },
      actionButtons: ['Upload Crop Photo', 'Find KVK', 'Run Quality Check'],
      needsConfirmation: false,
    );
  }

  // ── SUBSIDY ───────────────────────────────────────────────────────
  ChatAgentResponse _handleSubsidyIntent() {
    _context.lastAgent = 'Compliance & Subsidy Agent';
    _context.lastIntent = 'SUBSIDY_INTENT';
    return ChatAgentResponse(
      intent: 'SUBSIDY_INTENT',
      agentName: 'Compliance & Subsidy Agent',
      title: 'Subsidy & Scheme Guide',
      message: '📋 Eligible government schemes for your profile:',
      summary: 'Subsidies available',
      cardType: 'subsidy',
      data: {},
      structuredCard: {
        'PM-KISAN': '₹2000/installment — Aadhaar, Bank Account, Land Record',
        'Kisan Credit Card': '4% interest on crop loans up to ₹3,00,000',
        'PMFBY Insurance': 'Yield & weather risk coverage, premium ₹300–500/season',
        'State Horticulture': '₹10,000–50,000 subsidy for fruits/vegetables',
        'FPO Support': 'Free — collective marketing, better pricing',
        'Documents Needed': 'Aadhaar, Bank passbook, Land record, ID proof',
      },
      actionButtons: ['View Documents Checklist', 'Get Form Help', 'Save Checklist'],
      needsConfirmation: false,
    );
  }

  // ── MICRO-COOP ────────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleMicroCoopIntent() async {
    if (_context.selectedCrop == null) {
      return await _showCropSelection(prefix: 'Which crop for the cooperative group?');
    }

    // Check if labor is requested
    final query = _context.lastQuery?.toLowerCase() ?? '';
    if (query.contains('harvesters') || query.contains('labor')) {
      return await _handleLaborIntent();
    }

    _context.lastAgent = 'Micro-Cooperative Agent';
    _context.lastIntent = 'MICRO_COOP_INTENT';

    // Use MicroCoopAgentService to find groups
    final coopService = MicroCoopAgentService();
    final groups = await coopService.discoverGroups();

    // Find groups matching current crop and location
    final matchingGroups = groups.where((g) =>
      g.crop == _context.selectedCrop &&
      g.location == _context.selectedLocation
    ).toList();

    if (matchingGroups.isEmpty) {
      return ChatAgentResponse(
        intent: 'MICRO_COOP_INTENT',
        agentName: 'Micro-Cooperative Agent',
        title: 'No Groups Found',
        message: 'No cooperative groups found for ${_context.selectedCrop} in ${_context.selectedLocation}. Upload more produce or check other locations.',
        summary: 'No coop groups',
        data: {'crop': _context.selectedCrop},
        actionButtons: ['Upload Produce', 'View All Groups'],
        needsConfirmation: false,
      );
    }

    final group = matchingGroups.first;
    final memberCount = group.members.length;
    final totalQty = group.totalQuantityKg;
    final priceImprovement = group.expectedPriceImprovementPercent;
    final transportSaving = group.transportSavingPercent;

    return ChatAgentResponse(
      intent: 'MICRO_COOP_INTENT',
      agentName: 'Micro-Cooperative Agent',
      title: 'Micro-Coop Opportunity',
      message: '🤝 AI found ${memberCount} farmers growing ${group.crop} near ${group.location}.',
      summary: 'Coop opportunity',
      data: {'crop': _context.selectedCrop, 'group': group},
      structuredCard: {
        'Crop': group.crop,
        'Location': group.location,
        'Farmers Found': '$memberCount farmers',
        'Combined Quantity': '${totalQty.toStringAsFixed(0)} kg',
        'Expected Price Improvement': '+${priceImprovement.toStringAsFixed(0)}%',
        'Transport Saving': '${transportSaving.toStringAsFixed(0)}%',
        'Target Buyer': group.targetBuyerType,
        'Status': group.status,
      },
      actionButtons: ['View Micro-Coop', 'Create Group', 'Find Labor', 'Share Transport'],
      needsConfirmation: false,
    );
  }

  // ── LABOR MATCHING ────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleLaborIntent() async {
    _context.lastAgent = 'Labor Matching Agent';
    _context.lastIntent = 'MICRO_COOP_INTENT';

    // Use LaborResourceService
    final laborService = LaborResourceService();
    final labors = await laborService.getLaborResources(
      skillType: 'harvesting',
      location: _context.selectedLocation,
    );

    if (labors.isEmpty) {
      return ChatAgentResponse(
        intent: 'MICRO_COOP_INTENT',
        agentName: 'Labor Matching Agent',
        title: 'No Labor Available',
        message: 'No harvesting labor found in ${_context.selectedLocation}. Try expanding search or check other locations.',
        summary: 'No labor',
        data: {},
        actionButtons: ['Search Wider Area', 'Post Labor Request'],
        needsConfirmation: false,
      );
    }

    return ChatAgentResponse(
      intent: 'MICRO_COOP_INTENT',
      agentName: 'Labor Matching Agent',
      title: 'Available Harvesters',
      message: '👷 Found ${labors.length} harvesters in ${_context.selectedLocation}:',
      summary: 'Labor matches',
      data: {'labors': labors},
      structuredCard: {
        'Skill Type': 'Harvesting',
        'Location': _context.selectedLocation ?? 'Your area',
        'Available Workers': '${labors.length} found',
        'Rate Range': '₹${labors.map((l) => l.ratePerDay).reduce((a, b) => a < b ? a : b)}–${labors.map((l) => l.ratePerDay).reduce((a, b) => a > b ? a : b)}/day',
        'Top Rated': labors.where((l) => l.rating >= 4.5).length > 0 ? '${labors.where((l) => l.rating >= 4.5).length} with 4.5+ rating' : 'Check individual ratings',
      },
      actionButtons: ['Request Labor', 'View Details', 'Contact All'],
      needsConfirmation: false,
    );
  }

  // ── COMMUNITY ─────────────────────────────────────────────────────
  Future<ChatAgentResponse> _handleCommunityIntent() async {
    if (_context.selectedCrop == null) {
      return await _showCropSelection(prefix: 'Which crop do you want to donate?');
    }
    _context.lastAgent = 'Community Impact Agent';
    _context.lastIntent = 'COMMUNITY_INTENT';
    final qty = _context.selectedQuantityKg;
    return ChatAgentResponse(
      intent: 'COMMUNITY_INTENT',
      agentName: 'Community Impact Agent',
      title: 'Community Donation Match',
      message: '❤️ Community impact match found!',
      summary: 'Community match',
      cardType: 'community',
      data: {'crop': _context.selectedCrop, 'quantity': qty},
      structuredCard: {
        'Your Surplus': '${_context.selectedCrop}${qty != null ? " • $qty kg" : ""}',
        'Matched Institution': 'Orphanage, Muzaffarpur',
        'Meals Supported': '~150 meals/week',
        'Deliveries': '2–3 per month',
        'Children Benefited': qty != null ? '${qty ~/ 5}+' : '30+',
        'Waste Avoided': '100% — zero food waste',
        'Receipt': 'Tax receipt issued if required',
      },
      actionButtons: ['Confirm Supply', 'Schedule Pickup', 'View Impact Stories'],
      needsConfirmation: false,
    );
  }

  // ── NEWSLETTER ────────────────────────────────────────────────────
  ChatAgentResponse _handleNewsletterIntent() {
    _context.lastAgent = 'Trends & Newsletter Agent';
    _context.lastIntent = 'NEWSLETTER_INTENT';
    return ChatAgentResponse(
      intent: 'NEWSLETTER_INTENT',
      agentName: 'Trends & Newsletter Agent',
      title: "Today's Farming Advisory",
      message: '📰 Daily advisory for ${_context.selectedCrop ?? "your crops"}:',
      summary: 'Daily advice',
      cardType: 'subsidy',
      data: {'crop': _context.selectedCrop ?? 'crops'},
      structuredCard: {
        'Market Trend': 'Tomato ↑8%, Onion stable, Wheat demand firm',
        'Weather (Bihar)': '🌦️ 28°C, 60% humidity, rain in 3 days',
        'Your Crop': _context.selectedCrop != null ? 'Good day to harvest if ready' : 'Update your crop listing',
        'Action 1': 'Check prices between 10–11 AM (peak window)',
        'Action 2': 'Transport early — traffic clears by 6 AM',
        'Action 3': 'Store in cool shaded area after harvest',
        'Tip': 'Cooperative selling gives 18% better rate on 3+ ton lots',
      },
      actionButtons: ['View Market Trends', 'Check Weather', 'Subscribe to Daily'],
      needsConfirmation: false,
    );
  }

  // ── GENERAL ───────────────────────────────────────────────────────
  ChatAgentResponse _handleGeneralIntent() {
    _context.lastAgent = 'General Assistant';
    _context.lastIntent = 'GENERAL_INTENT';
    return ChatAgentResponse(
      intent: 'GENERAL_INTENT',
      agentName: 'General Assistant',
      title: 'How Can I Help?',
      message: '🌾 Welcome to AgriSeva Multi-Agent Assistant!\n\nI can help you with selling, transport, subsidies, crop health, cooperatives, and community supply.\n\nWhat would you like to do?',
      summary: 'General assistance',
      data: {},
      actionButtons: ['Sell Crop', 'Negotiate Higher', 'Show Buyers', 'Transport', 'Crop Health', 'Subsidies'],
      needsConfirmation: false,
    );
  }

  List<Map<String, String>> _defaultCropOptions() => [
    {'name': 'Tomato', 'emoji': '🍅'},
    {'name': 'Potato', 'emoji': '🥔'},
    {'name': 'Onion', 'emoji': '🧅'},
    {'name': 'Wheat', 'emoji': '🌾'},
    {'name': 'Rice', 'emoji': '🍚'},
    {'name': 'Maize', 'emoji': '🌽'},
    {'name': 'Chilli', 'emoji': '🌶️'},
    {'name': 'Brinjal', 'emoji': '🍆'},
    {'name': 'Cucumber', 'emoji': '🥒'},
  ];

  String _cropEmoji(String crop) {
    const map = {
      'Tomato': '🍅', 'Potato': '🥔', 'Onion': '🧅', 'Wheat': '🌾',
      'Rice': '🍚', 'Maize': '🌽', 'Chilli': '🌶️', 'Brinjal': '🍆',
      'Cucumber': '🥒', 'Cabbage': '🥬', 'Carrot': '🥕', 'Soybean': '🫘',
    };
    return map[crop] ?? '🌱';
  }

  String? _extractCropFromQuery(String q) {
    const cropMap = {
      'tomato': 'Tomato', 'tamatar': 'Tomato',
      'potato': 'Potato', 'aloo': 'Potato',
      'onion': 'Onion', 'pyaaz': 'Onion', 'pyaz': 'Onion',
      'wheat': 'Wheat', 'gehun': 'Wheat',
      'rice': 'Rice', 'dhan': 'Rice', 'chawal': 'Rice',
      'maize': 'Maize', 'makka': 'Maize',
      'brinjal': 'Brinjal', 'baingan': 'Brinjal',
      'chilli': 'Chilli', 'mirchi': 'Chilli',
      'okra': 'Okra', 'bhindi': 'Okra',
      'cucumber': 'Cucumber', 'carrot': 'Carrot',
      'cabbage': 'Cabbage', 'spinach': 'Spinach',
      'peas': 'Peas', 'beans': 'Beans',
    };
    for (final e in cropMap.entries) {
      if (q.contains(e.key)) return e.value;
    }
    return null;
  }

  /// Called when user taps a crop chip from a saved listing
  Future<ChatAgentResponse> selectCropFromListing(Map<String, String> listing) async {
    _context.updateWithCrop(
      listing['name'] ?? '',
      int.tryParse(listing['quantity']?.replaceAll(RegExp(r'[^0-9]'), '') ?? ''),
      listing['location'],
      id: listing['id'],
      qualityGrade: listing['grade'],
    );
    await SharedPreferences.getInstance()
        .then((p) => p.setString('lastSelectedCrop', listing['name'] ?? ''));
    return await _handleIntentWithContext(_context.lastIntent);
  }
}

extension MarketPriceJson on MarketPrice {
  Map<String, dynamic> toJson() => {
    'state': state, 'district': district, 'market': market,
    'commodity': commodity, 'variety': variety, 'grade': grade,
    'arrivalDate': arrivalDate, 'minPrice': minPrice,
    'maxPrice': maxPrice, 'modalPrice': modalPrice,
  };
}
