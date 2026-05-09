class AgriVoiceAIService {
  String generateAdvisory(String intent, Map<String, dynamic> data) {
    switch (intent) {
      case 'QUALITY_INTENT':
        return _generateQualityAdvisory(data);
      case 'GENERAL_INTENT':
        return _generateGeneralAdvisory();
      default:
        return 'I can help with crop care, market prices, transport, subsidies, and more. What would you like to know?';
    }
  }

  String _generateQualityAdvisory(Map<String, dynamic> data) {
    final crop = data['crop'];
    final label = crop != null ? 'For $crop leaves with spots' : 'For your crop with leaf spots';
    return '$label, please upload a photo for accurate diagnosis. In the meantime:\n\n'
        '• Remove affected leaves to prevent spread\n'
        '• Avoid overwatering\n'
        '• Ensure good air circulation\n'
        '• Consult your local KVK or agriculture officer for approved pesticides\n\n'
        'Upload a crop photo for better guidance.';
  }

  String _generateGeneralAdvisory() {
    return 'Here\'s today\'s farming advice:\n\n'
        '• Check market prices before selling\n'
        '• Keep crops healthy with proper irrigation\n'
        '• Explore government subsidies for better yields\n'
        '• Consider cooperative selling for better rates\n\n'
        'What specific help do you need?';
  }
}