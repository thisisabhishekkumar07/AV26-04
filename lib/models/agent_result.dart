class AgentResult {
  final String agentName;
  final String status;
  final String summary;
  final List<String> insights;
  final Map<String, dynamic> data;

  AgentResult({
    required this.agentName,
    required this.status,
    required this.summary,
    required this.insights,
    required this.data,
  });

  bool get isError => status.toLowerCase() == 'error';
}
