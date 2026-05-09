import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_agent_response.dart';
import 'market_price_service.dart';
import 'agri_voice_ai_service.dart';

class ChatAgentRouterService {
  final MarketPriceService _marketService = MarketPriceService();
  final AgriVoiceAIService _aiService = AgriVoiceAIService();

  Future<ChatAgentResponse> processQuery(String query) async {
    String intent = _detectIntent(query);
    String crop = await _getCropContext(query);

    switch (intent) {
      case 'SELL_INTENT':
        return await _handleSellIntent(crop);
      case 'NEGOTIATION_INTENT':
        return _handleNegotiationIntent(crop);
      case 'TRANSPORT_INTENT':
        return _handleTransportIntent();
      case 'SUBSIDY_INTENT':
        return _handleSubsidyIntent();
      case 'QUALITY_INTENT':
        return _handleQualityIntent(crop);
      case 'MICRO_COOP_INTENT':
        return _handleMicroCoopIntent();
      case 'COMMUNITY_INTENT':
        return _handleCommunityIntent();
      case 'NEWSLETTER_INTENT':
        return _handleNewsletterIntent();
      default:
        return _handleGeneralIntent();
    }
  }

  String _detectIntent(String query) {
    query = query.toLowerCase();
    if (query.contains('sell') || query.contains('bechna') || query.contains('price') && query.contains('batao')) {
      return 'SELL_INTENT';
    } else if (query.contains('negotiate') || query.contains('bargain') || query.contains('kam rate')) {
      return 'NEGOTIATION_INTENT';
    } else if (query.contains('transport') || query.contains('gaadi') || query.contains('vehicle')) {
      return 'TRANSPORT_INTENT';
    } else if (query.contains('subsidy') || query.contains('scheme') || query.contains('government') || query.contains('pm kisan')) {
      return 'SUBSIDY_INTENT';
    } else if (query.contains('spots') || query.contains('disease') || query.contains('fungus') || query.contains('pesticide') || query.contains('yellow leaves') || query.contains('insects')) {
      return 'QUALITY_INTENT';
    } else if (query.contains('cooperative') || query.contains('coop') || query.contains('together') || query.contains('group')) {
      return 'MICRO_COOP_INTENT';
    } else if (query.contains('donate') || query.contains('orphanage') || query.contains('surplus') || query.contains('waste')) {
      return 'COMMUNITY_INTENT';
    } else if (query.contains('advice') || query.contains('update') || query.contains('today') || query.contains('weather')) {
      return 'NEWSLETTER_INTENT';
    }
    return 'GENERAL_INTENT';
  }

  Future<String> _getCropContext(String query) async {
    // Check query first
    String crop = _extractCropFromQuery(query);
    if (crop.isNotEmpty) return crop;

    // Check SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    crop = prefs.getString('lastSelectedCrop') ?? '';
    if (crop.isNotEmpty) return crop;

    // Default
    return '';
  }

  String _extractCropFromQuery(String query) {
    query = query.toLowerCase();
    Map<String, String> cropMap = {
      'tomato': 'Tomato', 'tamatar': 'Tomato',
      'potato': 'Potato', 'aloo': 'Potato',
      'onion': 'Onion', 'pyaaz': 'Onion', 'pyaz': 'Onion',
      'wheat': 'Wheat', 'gehun': 'Wheat',
      'rice': 'Rice', 'dhan': 'Rice', 'chawal': 'Rice',
      'maize': 'Maize', 'makka': 'Maize',
      'brinjal': 'Brinjal', 'baingan': 'Brinjal',
      'chilli': 'Chilli', 'mirchi': 'Chilli',
      'okra': 'Okra', 'bhindi': 'Okra',
      'spinach': 'Spinach',
      'carrot': 'Carrot',
      'cucumber': 'Cucumber',
      'cabbage': 'Cabbage',
      'cauliflower': 'Cauliflower',
      'beans': 'Beans',
      'peas': 'Peas',
      'mango': 'Mango',
      'banana': 'Banana',
    };

    for (var entry in cropMap.entries) {
      if (query.contains(entry.key)) {
        return entry.value;
      }
    }
    return '';
  }

  Future<ChatAgentResponse> _handleSellIntent(String crop) async {
    if (crop.isEmpty) {
      return ChatAgentResponse(
        intent: 'SELL_INTENT',
        agentName: 'Scout Agent + Negotiator Agent',
        title: 'Sell Your Crop',
        message: 'Which crop do you want to sell?',
        summary: 'Crop selection needed',
        data: {},
        actionButtons: [],
        needsConfirmation: false,
      );
    }

    try {
      List<MarketPrice> prices = await _marketService.fetchPrices(commodity: crop, state: 'Uttar Pradesh');
      if (prices.isEmpty) {
        return ChatAgentResponse(
          intent: 'SELL_INTENT',
          agentName: 'Scout Agent + Negotiator Agent',
          title: 'Market Prices',
          message: 'No live prices found for $crop in Uttar Pradesh.',
          summary: 'No data available',
          data: {'crop': crop},
          actionButtons: ['View Markets'],
          needsConfirmation: false,
        );
      }

      MarketPrice best = prices.reduce((a, b) => a.modalPrice > b.modalPrice ? a : b);
      double perKg = best.modalPrice / 100;

      return ChatAgentResponse(
        intent: 'SELL_INTENT',
        agentName: 'Scout Agent + Negotiator Agent',
        title: 'Best Price Found',
        message: 'Best mandi for $crop: ${best.market}, ${best.district}\n'
            'Modal Price: ₹${best.modalPrice}/qtl (₹${perKg.toStringAsFixed(2)}/kg)\n'
            'Range: ₹${best.minPrice}-₹${best.maxPrice}/qtl\n\n'
            'Do you want to create a sell request at ₹${perKg.toStringAsFixed(2)}/kg?',
        summary: 'Sell request confirmation',
        data: {'crop': crop, 'bestPrice': best, 'perKg': perKg},
        actionButtons: ['Confirm Sell', 'Negotiate Higher', 'View Markets'],
        needsConfirmation: true,
        confirmationType: 'SELL',
      );
    } catch (e) {
      return ChatAgentResponse(
        intent: 'SELL_INTENT',
        agentName: 'Scout Agent + Negotiator Agent',
        title: 'Market Prices',
        message: 'Unable to fetch live prices. Please try again.',
        summary: 'API error',
        data: {'crop': crop},
        actionButtons: ['View Markets'],
        needsConfirmation: false,
      );
    }
  }

  ChatAgentResponse _handleNegotiationIntent(String crop) {
    return ChatAgentResponse(
      intent: 'NEGOTIATION_INTENT',
      agentName: 'Negotiator Agent',
      title: 'Price Negotiation',
      message: 'Buyer offered: ₹50/kg\nYour target: ₹55/kg\nSuggested counter: ₹52/kg\n\n'
          'Message template: "Sir, market rate is ₹55/kg, can we settle at ₹52/kg?"',
      summary: 'Negotiation advice',
      data: {'crop': crop},
      actionButtons: ['Copy Message', 'Send to Buyer', 'Accept Offer'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleTransportIntent() {
    return ChatAgentResponse(
      intent: 'TRANSPORT_INTENT',
      agentName: 'Logistics Agent',
      title: 'Transport Options',
      message: 'Recommended for 250kg load:\n\n'
          '🚛 Auto Tempo\n'
          '• Capacity: 250kg\n'
          '• Rate: ₹550\n'
          '• Time: 3hr\n'
          '• Cheapest option\n\n'
          'Other options available. Book now?',
      summary: 'Transport recommendation',
      data: {},
      actionButtons: ['Book Transport', 'Call Driver', 'Compare Again'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleSubsidyIntent() {
    return ChatAgentResponse(
      intent: 'SUBSIDY_INTENT',
      agentName: 'Compliance & Subsidy Agent',
      title: 'Government Schemes',
      message: 'Available schemes:\n\n'
          '🏛️ PM-KISAN\n'
          '💰 ₹6,000/year for farmers\n'
          '📋 Required: Aadhaar, Bank details\n\n'
          '🏦 Kisan Credit Card\n'
          '💳 Low-interest loans\n'
          '📋 Required: Land records, Bank account\n\n'
          'Check eligibility and apply online.',
      summary: 'Subsidy information',
      data: {},
      actionButtons: ['View Documents', 'Get Form Help', 'Mark Eligible'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleQualityIntent(String crop) {
    String message = _aiService.generateAdvisory('QUALITY_INTENT', {'crop': crop});
    return ChatAgentResponse(
      intent: 'QUALITY_INTENT',
      agentName: 'Quality & Verification Agent',
      title: 'Crop Health Advice',
      message: message,
      summary: 'Disease advisory',
      data: {'crop': crop},
      actionButtons: ['Upload Crop Photo', 'Run Quality Check', 'Find KVK'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleMicroCoopIntent() {
    return ChatAgentResponse(
      intent: 'MICRO_COOP_INTENT',
      agentName: 'Micro-Cooperative Agent',
      title: 'Nearby Farmers',
      message: 'Found 5 nearby farmers:\n\n'
          '👥 Combined lot: 520kg\n'
          '📈 Bargaining power: +18%\n'
          '🚛 Transport sharing: Possible\n\n'
          'Form a group for better prices?',
      summary: 'Cooperative opportunity',
      data: {},
      actionButtons: ['Create Group Lot', 'Invite Farmers', 'View Members'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleCommunityIntent() {
    return ChatAgentResponse(
      intent: 'COMMUNITY_INTENT',
      agentName: 'Community Impact Agent',
      title: 'Surplus Donation',
      message: 'Nearby orphanage: Sunshine Children Home\n\n'
          '🍎 Possible supply: 30kg vegetables\n'
          '👨‍👩‍👧‍👦 Meals supported: 90\n'
          '♻️ Waste avoided: 30kg\n\n'
          'Schedule pickup?',
      summary: 'Community donation',
      data: {},
      actionButtons: ['Confirm Supply', 'View Institution', 'Schedule Pickup'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleNewsletterIntent() {
    return ChatAgentResponse(
      intent: 'NEWSLETTER_INTENT',
      agentName: 'Trends & Newsletter Agent',
      title: 'Today\'s Farming Update',
      message: '📊 Market: Tomato prices stable at ₹50/kg\n'
          '🌤️ Weather: Sunny, good for harvesting\n'
          '🌱 Care: Check for pests in leafy vegetables\n'
          '💰 Subsidy: PM-KISAN payment due this week\n'
          '🎯 Action: Sell surplus before weekend',
      summary: 'Daily briefing',
      data: {},
      actionButtons: ['Read Aloud', 'Share on WhatsApp', 'Set Reminder'],
      needsConfirmation: false,
    );
  }

  ChatAgentResponse _handleGeneralIntent() {
    return ChatAgentResponse(
      intent: 'GENERAL_INTENT',
      agentName: 'General Assistant',
      title: 'How can I help?',
      message: 'You can ask me to:\n\n'
          '• Sell your crop and check prices\n'
          '• Negotiate better rates\n'
          '• Find transport options\n'
          '• Check government subsidies\n'
          '• Diagnose crop problems\n'
          '• Form farmer cooperatives\n'
          '• Donate surplus produce\n'
          '• Get daily farming advice',
      summary: 'Guidance provided',
      data: {},
      actionButtons: [],
      needsConfirmation: false,
    );
  }
}