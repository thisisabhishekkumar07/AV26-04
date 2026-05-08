import 'package:flutter/material.dart';
import '../models/agent_result.dart';

class AgentResultScreen extends StatelessWidget {
  final List<AgentResult> results;

  const AgentResultScreen({super.key, required this.results});

  String get _finalRecommendation {
    final quality = results.firstWhere(
      (item) => item.agentName.contains('Quality'),
      orElse: () => results.first,
    );
    final scout = results.firstWhere(
      (item) => item.agentName.contains('Scout'),
      orElse: () => results.first,
    );
    final grade = quality.data['grade']?.toString() ?? 'A';
    final market = scout.data['bestMarket']?.toString() ?? 'nearby mandi';
    return
        'Sell Grade-$grade crops through $market within 48 hours. Join a micro-cooperative lot to improve bargaining power and reserve surplus for community supply.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F5),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A5C36), Color(0xFF41A16F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'AgriSeva Action Plan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Autonomous multi-agent recommendation for your produce',
                          style: TextStyle(
                            color: Color(0xFFD6F9D8),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.checklist_rtl_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  children: [
                    _buildRecommendationCard(),
                    const SizedBox(height: 18),
                    _buildMetricsGrid(),
                    const SizedBox(height: 18),
                    ...results.map((result) => _buildResultCard(result)).toList(),
                    const SizedBox(height: 18),
                    _buildButtonRow(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Final Recommendation',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A3F2D))),
          const SizedBox(height: 12),
          Text(
            _finalRecommendation,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF2D5139),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _metricCard('Income improvement', '+17%', Colors.green.shade700),
        _metricCard('Loss reduced', '30 kg', Colors.orange.shade700),
        _metricCard('Meals supported', '90', Colors.blue.shade700),
        _metricCard('Subsidy opportunity', '1', Colors.teal.shade700),
        _metricCard('Logistics cost', '₹780', Colors.brown.shade700),
      ],
    );
  }

  Widget _metricCard(String title, String value, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.14), color.withOpacity(0.04)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color.withOpacity(0.95),
              )),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
              )),
        ],
      ),
    );
  }

  Widget _buildResultCard(AgentResult result) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(result.agentName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF153824),
                    )),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: result.isError
                      ? const Color(0xFFFEF0F0)
                      : const Color(0xFFE8F7EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  result.isError ? 'Error' : 'Completed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: result.isError
                        ? const Color(0xFFD32F2F)
                        : const Color(0xFF1A5C36),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(result.summary,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Color(0xFF415A44),
              )),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: result.insights
                .map((insight) => _chipLabel(insight, Color(0xFF1A5C36)))
                .toList(),
          ),
          const SizedBox(height: 14),
          if (result.data.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: result.data.entries
                  .map((entry) => _dataBadge(entry.key, entry.value.toString()))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _chipLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          )),
    );
  }

  Widget _dataBadge(String key, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDAEAE4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(key,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4A6F5F),
              )),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E3B2E),
              )),
        ],
      ),
    );
  }

  Widget _buildButtonRow(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Contact Buyer feature is not implemented yet.'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A5C36),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Contact Buyer',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('WhatsApp summary generated for copy.'),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF1A5C36)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Generate WhatsApp Summary',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A5C36))),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/farmer-dashboard',
                (route) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF1A5C36)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Back to Dashboard',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A5C36))),
          ),
        ),
      ],
    );
  }
}
