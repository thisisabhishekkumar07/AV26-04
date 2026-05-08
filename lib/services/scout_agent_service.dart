import '../models/agent_result.dart';
import '../models/farmer_produce_request.dart';
import 'market_price_service.dart';

class ScoutAgentService {
  static Future<AgentResult> runMarketScouting(
      FarmerProduceRequest request) async {
    try {
      final state = request.location.contains(',')
          ? request.location.split(',').last.trim()
          : request.location.trim();
      final prices = await MarketPriceService.fetchPrices(
        commodity: request.crop,
        state: state,
      );
      if (prices.isEmpty) {
        return AgentResult(
          agentName: 'Scout Agent',
          status: 'completed',
          summary: 'No live mandi prices could be found for this crop.',
          insights: [
            'Market intelligence could not locate a strong price signal.',
            'Try expanding the state filter or checking later.',
          ],
          data: {},
        );
      }

      final best = prices.reduce((a, b) => a.modalPrice >= b.modalPrice ? a : b);
      final perKg = best.modalPrice / 100;
      final recommendation = perKg >= 7.5
          ? 'Sell now in ${best.market}'
          : 'Wait for a better mandi opportunity';

      return AgentResult(
        agentName: 'Scout Agent',
        status: 'completed',
        summary:
            'Market intelligence identified the best mandi for ${request.crop}.',
        insights: [
          'Best mandi: ${best.market}',
          'Location: ${best.district}, ${best.state}',
          'Modal price: ₹${best.modalPrice.toStringAsFixed(0)}/qtl',
          'Per kg price: ₹${perKg.toStringAsFixed(2)}',
          recommendation,
        ],
        data: {
          'bestMarket': best.market,
          'district': best.district,
          'state': best.state,
          'modalPrice': best.modalPrice,
          'perKg': perKg,
          'recommendation': recommendation,
        },
      );
    } catch (error) {
      return AgentResult(
        agentName: 'Scout Agent',
        status: 'error',
        summary: 'Failed to fetch live mandi prices.',
        insights: [
          'Live backend request failed.',
          'The agent will continue with fallback planning.',
          'Check network or API availability.',
        ],
        data: {
          'error': error.toString(),
        },
      );
    }
  }
}
