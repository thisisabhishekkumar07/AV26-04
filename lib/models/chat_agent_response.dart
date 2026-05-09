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

  ChatAgentResponse({
    required this.intent,
    required this.agentName,
    required this.title,
    required this.message,
    required this.summary,
    required this.data,
    required this.actionButtons,
    required this.needsConfirmation,
    this.confirmationType,
  });
}