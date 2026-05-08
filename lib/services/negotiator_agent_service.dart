import '../models/agent_result.dart';
import '../models/farmer_produce_request.dart';

class NegotiatorAgentService {
  static Future<AgentResult> runNegotiation(
    FarmerProduceRequest request, {
    required String qualityGrade,
    required double modalPrice,
  }) async {
    await Future.delayed(const Duration(milliseconds: 650));

    final initialOffer = (modalPrice * 0.85).roundToDouble();
    final counterOffer = (modalPrice * 0.93).roundToDouble();
    final finalPrice = (modalPrice * 0.97).roundToDouble();

    return AgentResult(
      agentName: 'Negotiator Agent',
      status: 'completed',
      summary:
          'Negotiation strategy crafted based on quality grade $qualityGrade and market signal.',
      insights: [
        'Buyer initial offer estimated at ₹$initialOffer/qtl.',
        'AI counter offer suggested at ₹$counterOffer/qtl.',
        'Target final price recommended at ₹$finalPrice/qtl.',
        'Confidence level: High.',
      ],
      data: {
        'qualityGrade': qualityGrade,
        'initialOffer': '₹${initialOffer.toStringAsFixed(0)}/qtl',
        'counterOffer': '₹${counterOffer.toStringAsFixed(0)}/qtl',
        'finalPrice': '₹${finalPrice.toStringAsFixed(0)}/qtl',
        'confidence': 'High',
      },
    );
  }
}
