import '../models/agent_result.dart';
import '../models/farmer_produce_request.dart';

class LogisticsSubsidyAgentService {
  static Future<AgentResult> runLogisticsAndSubsidy(
      FarmerProduceRequest request) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return AgentResult(
      agentName: 'Logistics & Subsidy Agent',
      status: 'completed',
      summary:
          'Transport route, cost, and subsidy support were planned for efficient delivery.',
      insights: [
        'Vehicle recommended: Mini truck.',
        'Distance estimated: 36 km.',
        'Estimated cost: ₹780.',
        'Eligible subsidy scheme: FPO aggregation support.',
        'Required documents: Aadhaar, Bank passbook, Land record.',
      ],
      data: {
        'vehicle': 'Mini truck',
        'distance': '36 km',
        'cost': '₹780',
        'scheme': 'FPO aggregation support',
        'documents': 'Aadhaar, Bank passbook, Land record',
      },
    );
  }
}
