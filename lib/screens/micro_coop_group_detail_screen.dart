import 'package:flutter/material.dart';
import '../models/labor_resource.dart';
import '../models/micro_coop_group.dart';
import '../models/micro_coop_member.dart';
import '../services/labor_resource_service.dart';
import '../services/micro_coop_agent_service.dart';

class MicroCoopGroupDetailScreen extends StatefulWidget {
  final MicroCoopGroup group;

  const MicroCoopGroupDetailScreen({super.key, required this.group});

  @override
  State<MicroCoopGroupDetailScreen> createState() => _MicroCoopGroupDetailScreenState();
}

class _MicroCoopGroupDetailScreenState extends State<MicroCoopGroupDetailScreen> {
  final MicroCoopAgentService _service = MicroCoopAgentService();
  final LaborResourceService _laborService = LaborResourceService();
  List<LaborResource> _laborResources = [];
  bool _isLoadingLabor = true;
  double _finalPricePerKg = 0.0;
  double _transportCost = 0.0;
  Map<String, double> _profitDistribution = {};

  @override
  void initState() {
    super.initState();
    _loadLaborResources();
  }

  Future<void> _loadLaborResources() async {
    setState(() => _isLoadingLabor = true);
    try {
      final resources = await _laborService.getLaborResources(
        skillType: 'harvesting',
        location: widget.group.location,
      );
      setState(() => _laborResources = resources);
    } catch (_) {
      setState(() => _laborResources = []);
    } finally {
      setState(() => _isLoadingLabor = false);
    }
  }

  Future<void> _updateConsent(String memberId, String status) async {
    await _service.updateConsent(widget.group.id, memberId, status);
    final groups = await _service.getSavedGroups();
    final updatedGroup = groups.firstWhere((g) => g.id == widget.group.id, orElse: () => widget.group);
    setState(() {
      widget.group.members.clear();
      widget.group.members.addAll(updatedGroup.members);
    });
  }

  void _calculateDistribution() {
    final totalRevenue = widget.group.totalQuantityKg * _finalPricePerKg;
    final netRevenue = totalRevenue - _transportCost;
    final memberShares = <String, double>{};

    for (final member in widget.group.members) {
      final contributionPercent = member.quantityKg / widget.group.totalQuantityKg;
      memberShares[member.farmerName] = netRevenue * contributionPercent;
    }

    setState(() {
      _profitDistribution = {
        'totalRevenue': totalRevenue,
        'netRevenue': netRevenue,
        ...memberShares,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FF),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C3FB5), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.group.groupName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${widget.group.members.length} farmers • ${widget.group.totalQuantityKg.toStringAsFixed(0)} kg ${widget.group.crop}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    children: [
                      _buildGroupSummary(),
                      const SizedBox(height: 20),
                      _buildMemberConsents(),
                      const SizedBox(height: 20),
                      _buildOperations(),
                      const SizedBox(height: 20),
                      _buildLaborMatching(),
                      const SizedBox(height: 20),
                      _buildProfitDistribution(),
                      const SizedBox(height: 20),
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Group Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'Total Quantity',
                  '${widget.group.totalQuantityKg.toStringAsFixed(0)} kg',
                  Icons.inventory,
                  const Color(0xFF6C3FB5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  'Expected Price',
                  '₹${widget.group.suggestedPricePerKg.toStringAsFixed(0)}/kg',
                  Icons.attach_money,
                  const Color(0xFF1A5C36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'Price Improvement',
                  '+${widget.group.expectedPriceImprovementPercent.toStringAsFixed(0)}%',
                  Icons.trending_up,
                  const Color(0xFF1A5C36),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  'Transport Saving',
                  '${widget.group.transportSavingPercent.toStringAsFixed(0)}%',
                  Icons.local_shipping,
                  const Color(0xFF6C3FB5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.business, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                'Target: ${widget.group.targetBuyerType}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.group.status,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: color.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberConsents() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Member Consents',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 16),
          ...widget.group.members.map((member) => _buildMemberConsent(member)),
        ],
      ),
    );
  }

  Widget _buildMemberConsent(MicroCoopMember member) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6C3FB5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.person, color: Color(0xFF6C3FB5), size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.farmerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2B22),
                  ),
                ),
                Text(
                  '${member.quantityKg.toStringAsFixed(0)} kg • ${member.qualityGrade} • ₹${member.expectedPricePerKg.toStringAsFixed(0)}/kg',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: member.consentStatus == 'approved'
                  ? const Color(0xFF1A5C36)
                  : member.consentStatus == 'pending'
                      ? Colors.orange
                      : Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              member.consentStatus,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (member.consentStatus == 'pending') ...[
            const SizedBox(width: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _updateConsent(member.id, 'approved'),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A5C36),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => _updateConsent(member.id, 'declined'),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOperations() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Operations',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 16),
          _buildOperationItem('Collective Selling', 'Negotiate better prices as a group', Icons.sell),
          _buildOperationItem('Shared Logistics', 'Reduce transport costs through bulk shipping', Icons.local_shipping),
          _buildOperationItem('Subsidy Applications', 'Apply for government subsidies together', Icons.assignment),
          _buildOperationItem('Labor Sharing', 'Share harvesting and processing resources', Icons.people),
        ],
      ),
    );
  }

  Widget _buildOperationItem(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6C3FB5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF6C3FB5), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaborMatching() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Labor Resources',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoadingLabor)
            const Center(child: CircularProgressIndicator())
          else if (_laborResources.isEmpty)
            const Text('No labor resources available in this area')
          else
            ..._laborResources.map((labor) => _buildLaborCard(labor)),
        ],
      ),
    );
  }

  Widget _buildLaborCard(LaborResource labor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  labor.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A2B22)),
                ),
                const SizedBox(height: 4),
                Text(
                  '${labor.skillType} • ${labor.location} • ₹${labor.ratePerDay}/day',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, size: 12, color: Colors.orange),
                    Text(' ${labor.rating}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),

                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Labor request sent to ${labor.name}')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C3FB5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Request'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitDistribution() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profit Distribution Calculator',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Final Sale Price (₹/kg)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => _finalPricePerKg = double.tryParse(value) ?? 0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Transport Cost (₹)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => _transportCost = double.tryParse(value) ?? 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _calculateDistribution,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C3FB5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Calculate Distribution'),
          ),
          if (_profitDistribution.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Revenue: ₹${_profitDistribution['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Net Revenue: ₹${_profitDistribution['netRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ...widget.group.members.map((member) {
                    final share = _profitDistribution[member.farmerName] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${member.farmerName}: ₹${share.toStringAsFixed(2)} (${(member.quantityKg / widget.group.totalQuantityKg * 100).toStringAsFixed(1)}%)',
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Group confirmed! Status updated to active.')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A5C36),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Confirm Group'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Collective sell request created for demo')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C3FB5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Start Collective Sale'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () {
            final summary = 'Micro-Coop Summary:\n${widget.group.groupName}\n${widget.group.members.length} farmers\n${widget.group.totalQuantityKg} kg\nExpected improvement: ${widget.group.expectedPriceImprovementPercent}%';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Summary shared: $summary')),
            );
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF6C3FB5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Share Summary'),
        ),
      ],
    );
  }
}
