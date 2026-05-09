import 'buyer_match.dart';

class ChatAgentResponse {
  final String intent;
  final String agentName;
  final String title;
  final String message;
  final String summary;
  final Map<String, dynamic> data;
  final List<String> actionButtons;
  final bool needsConfirmation;
  final String? confirmationType;
  final List<Map<String, String>>? cropOptions; // [{name, quantity, location, grade, id}, ...]
  final Map<String, dynamic>? structuredCard;
  final String? negotiationTemplate;
  final bool isProcessing;
  final List<BuyerMatch>? buyerMatches; // For buyer matching cards
  final String? cardType; // sell / negotiation / buyers / transport / quality / subsidy / community / crop_selection

  const ChatAgentResponse({
    required this.intent,
    required this.agentName,
    required this.title,
    required this.message,
    required this.summary,
    required this.data,
    required this.actionButtons,
    required this.needsConfirmation,
    this.confirmationType,
    this.cropOptions,
    this.structuredCard,
    this.negotiationTemplate,
    this.isProcessing = false,
    this.buyerMatches,
    this.cardType,
  });
}