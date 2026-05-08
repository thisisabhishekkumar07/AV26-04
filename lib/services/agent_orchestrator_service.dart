import '../models/agent_result.dart';
import '../models/farmer_produce_request.dart';
import 'community_impact_agent_service.dart';
import 'logistics_subsidy_agent_service.dart';
import 'micro_coop_agent_service.dart';
import 'negotiator_agent_service.dart';
import 'quality_agent_service.dart';
import 'scout_agent_service.dart';

class AgentOrchestratorService {
  static Future<List<AgentResult>> runAgents(
    FarmerProduceRequest request, {
    required void Function(int index, String status) onStepStatus,
  }) async {
    final results = <AgentResult>[];
    final steps = <Future<AgentResult> Function()>[
      () async {
        await Future.delayed(const Duration(milliseconds: 650));
        return AgentResult(
          agentName: 'Supervisor Agent',
          status: 'completed',
          summary:
              'AgriSeva coordinator initialized all downstream agents and aligned them to the produce request.',
          insights: [
            'Coordinated quality, market scouting, logistics and impact agents.',
            'Ensured fast, contextual action planning for the uploaded crop.',
          ],
          data: {
            'produce': request.crop,
            'quantity': '${request.quantity} kg',
            'location': request.location,
          },
        );
      },
      () => QualityAgentService.runQualityAnalysis(request),
      () => ScoutAgentService.runMarketScouting(request),
      () => MicroCoopAgentService.runCoopAnalysis(request),
      ( ) async {
        final quality = results.firstWhere(
          (item) => item.agentName == 'Quality & Verification Agent',
          orElse: () => AgentResult(
            agentName: 'Quality & Verification Agent',
            status: 'completed',
            summary: 'Fallback quality grade applied.',
            insights: ['Assumed quality grade A.'],
            data: {'grade': 'A'},
          ),
        );
        final scout = results.firstWhere(
          (item) => item.agentName == 'Scout Agent',
          orElse: () => AgentResult(
            agentName: 'Scout Agent',
            status: 'completed',
            summary: 'Fallback price data applied.',
            insights: ['No market scouting data available.'],
            data: {'modalPrice': 650.0},
          ),
        );
        return NegotiatorAgentService.runNegotiation(
          request,
          qualityGrade: quality.data['grade']?.toString() ?? 'A',
          modalPrice: (scout.data['modalPrice'] as double?) ?? 650.0,
        );
      },
      () => LogisticsSubsidyAgentService.runLogisticsAndSubsidy(request),
      () => CommunityImpactAgentService.runCommunityImpact(request),
    ];

    for (var index = 0; index < steps.length; index++) {
      onStepStatus(index, 'running');
      final result = await steps[index]();
      results.add(result);
      onStepStatus(index, 'completed');
      await Future.delayed(const Duration(milliseconds: 450));
    }

    return results;
  }
}
