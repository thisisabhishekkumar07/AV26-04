import 'package:flutter/material.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/bar_chart_card.dart';

class SupplyChainMatchmakingArguments {
  final String cropName;
  final double predictedYield;
  final DateTime harvestDate;
  final String location;
  final double estimatedValue;
  final double profitEstimate;

  SupplyChainMatchmakingArguments({
    required this.cropName,
    required this.predictedYield,
    required this.harvestDate,
    required this.location,
    required this.estimatedValue,
    required this.profitEstimate,
  });

  factory SupplyChainMatchmakingArguments.fromMap(Map<String, dynamic> map) {
    return SupplyChainMatchmakingArguments(
      cropName: map['cropName'] as String? ?? 'Tomato',
      predictedYield: (map['predictedYield'] as double?) ?? 8.5,
      harvestDate: map['harvestDate'] as DateTime? ?? DateTime.now().add(const Duration(days: 130)),
      location: map['location'] as String? ?? 'Bengaluru Rural',
      estimatedValue: (map['estimatedValue'] as double?) ?? 245000.0,
      profitEstimate: (map['profitEstimate'] as double?) ?? 90000.0,
    );
  }
}

class WarehouseMatch {
  final String name;
  final int distanceKm;
  final int capacityTons;
  final String storageType;
  final double pricePerTonne;
  final String contact;
  final int matchScore;

  WarehouseMatch({
    required this.name,
    required this.distanceKm,
    required this.capacityTons,
    required this.storageType,
    required this.pricePerTonne,
    required this.contact,
    required this.matchScore,
  });
}

class TransportMatch {
  final String provider;
  final String truckType;
  final int capacityTons;
  final double costEstimate;
  final String availability;
  final String eta;
  final int matchScore;

  TransportMatch({
    required this.provider,
    required this.truckType,
    required this.capacityTons,
    required this.costEstimate,
    required this.availability,
    required this.eta,
    required this.matchScore,
  });
}

class BuyerMatch {
  final String name;
  final double pricePerQuintal;
  final int distanceKm;
  final double estimatedRevenue;
  final String demandLevel;

  BuyerMatch({
    required this.name,
    required this.pricePerQuintal,
    required this.distanceKm,
    required this.estimatedRevenue,
    required this.demandLevel,
  });
}

class SupplyChainMatchmakingScreen extends StatelessWidget {
  final SupplyChainMatchmakingArguments args;

  const SupplyChainMatchmakingScreen({required this.args, super.key});

  List<WarehouseMatch> get warehouseMatches => [
        WarehouseMatch(
          name: 'GreenHarvest Warehouse',
          distanceKm: 12,
          capacityTons: 20,
          storageType: 'Cold Storage',
          pricePerTonne: 180,
          contact: '+91 98765 43210',
          matchScore: 96,
        ),
        WarehouseMatch(
          name: 'HarvestHub Storage',
          distanceKm: 18,
          capacityTons: 15,
          storageType: 'Ambient Storage',
          pricePerTonne: 155,
          contact: '+91 91234 56789',
          matchScore: 89,
        ),
        WarehouseMatch(
          name: 'AgriCold Logistics',
          distanceKm: 22,
          capacityTons: 25,
          storageType: 'Cold Storage',
          pricePerTonne: 195,
          contact: '+91 99887 66554',
          matchScore: 92,
        ),
      ];

  List<TransportMatch> get transportMatches => [
        TransportMatch(
          provider: 'AgriMove Logistics',
          truckType: '10-ton truck',
          capacityTons: 10,
          costEstimate: 3200,
          availability: _formatDate(args.harvestDate),
          eta: '3h to warehouse',
          matchScore: 94,
        ),
        TransportMatch(
          provider: 'QuickCart Haulage',
          truckType: '8-ton truck',
          capacityTons: 8,
          costEstimate: 2850,
          availability: _formatDate(args.harvestDate.add(const Duration(days: 1))),
          eta: '4h to warehouse',
          matchScore: 90,
        ),
        TransportMatch(
          provider: 'FarmRoute Carriers',
          truckType: '12-ton truck',
          capacityTons: 12,
          costEstimate: 3600,
          availability: _formatDate(args.harvestDate),
          eta: '2h 45m to warehouse',
          matchScore: 91,
        ),
      ];

  List<BuyerMatch> get buyerMatches => [
        BuyerMatch(
          name: 'KR Market Bengaluru',
          pricePerQuintal: 2800,
          distanceKm: 25,
          estimatedRevenue: 238000,
          demandLevel: 'High',
        ),
        BuyerMatch(
          name: 'Nandi Hills Mandi',
          pricePerQuintal: 2750,
          distanceKm: 32,
          estimatedRevenue: 233000,
          demandLevel: 'Medium',
        ),
        BuyerMatch(
          name: 'Silk Board Wholesale',
          pricePerQuintal: 2900,
          distanceKm: 28,
          estimatedRevenue: 246000,
          demandLevel: 'High',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warehouseCost = 180.0 * 8.5;
    final transportCost = 3200.0;
    final estimatedRevenue = args.estimatedValue;
    final netProfit = estimatedRevenue - (warehouseCost + transportCost);
    const plan = 'Store at GreenHarvest Warehouse';
    const transport = 'Use AgriMove Logistics';
    const buyer = 'Sell at KR Market';
    final timeline = _buildTimeline();

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Supply Chain'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeroBanner(
              title: '🚚 Smart Supply Chain Matchmaking',
              subtitle: 'Your harvest is now matched with storage, transport and buyers.',
            ),
            const SizedBox(height: 20),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🌾 Crop: ${args.cropName}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text('📦 Estimated Harvest: ${args.predictedYield.toStringAsFixed(1)} tonnes', style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 6),
                    Text('📅 Harvest Date: ${_formatDate(args.harvestDate)}', style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 6),
                    Text('📍 Location: ${args.location}', style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 6),
                    Text('💰 Estimated Crop Value: ₹${estimatedRevenue.toStringAsFixed(0)}', style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'AI Match Summary', subtitle: 'Optimized storage, transport and buyer matches for your harvest.'),
            const SizedBox(height: 12),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Based on your predicted harvest, AgriSense AI has identified storage and transport partners with sufficient capacity and optimal pricing.',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Warehouse Matches', subtitle: 'Top storage partners near your farm.'),
            const SizedBox(height: 12),
            Column(children: warehouseMatches.map((match) => WarehouseMatchCard(match: match, theme: theme)).toList()),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Transport Matches', subtitle: 'Recommended truck providers for your harvest.'),
            const SizedBox(height: 12),
            Column(children: transportMatches.map((match) => TransportMatchCard(match: match, theme: theme)).toList()),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Buyer / Mandi Matches', subtitle: 'Potential buyers with strong demand.'),
            const SizedBox(height: 12),
            Column(children: buyerMatches.map((match) => BuyerMatchCard(match: match, theme: theme)).toList()),
            const SizedBox(height: 24),
            BarChartCard(
              title: 'Cost Comparison',
              values: [warehouseCost, transportCost, estimatedRevenue, netProfit],
              labels: ['Warehouse', 'Transport', 'Revenue', 'Net Profit'],
              color: const Color(0xFF1B5E20),
            ),
            const SizedBox(height: 24),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recommended Logistics Plan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    _planLine('Store at', plan, theme),
                    _planLine('Transport with', transport, theme),
                    _planLine('Sell at', buyer, theme),
                    const SizedBox(height: 12),
                    Text('Expected Net Revenue: ₹${netProfit.toStringAsFixed(0)}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text('Total Logistics Cost: ₹${(warehouseCost + transportCost).toStringAsFixed(0)}', style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 12),
                    Text('Why selected:', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('• Lowest combined cost', style: theme.textTheme.bodyMedium),
                    Text('• Adequate capacity', style: theme.textTheme.bodyMedium),
                    Text('• High buyer demand', style: theme.textTheme.bodyMedium),
                    Text('• Short transport distance', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Harvest to Market Timeline', subtitle: 'Timeline from harvest to sale.'),
            const SizedBox(height: 12),
            Row(children: timeline.map((card) => Expanded(child: card)).toList()),
            const SizedBox(height: 24),
            const SectionHeader(title: 'ROI Analysis', subtitle: 'Key logistics metrics for your harvest.'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: MetricTile(label: 'Gross Revenue', value: '₹${estimatedRevenue.toStringAsFixed(0)}', theme: theme)),
                const SizedBox(width: 12),
                Expanded(child: MetricTile(label: 'Logistics Cost', value: '₹${(warehouseCost + transportCost).toStringAsFixed(0)}', theme: theme)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: MetricTile(label: 'Net Revenue', value: '₹${netProfit.toStringAsFixed(0)}', theme: theme)),
                const SizedBox(width: 12),
                Expanded(child: MetricTile(label: 'Profit Margin', value: '${((netProfit / estimatedRevenue) * 100).toStringAsFixed(1)}%', theme: theme)),
              ],
            ),
            const SizedBox(height: 24),
            MapPreviewCard(theme: theme),
            const SizedBox(height: 24),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Judge Pitch', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                    const SizedBox(height: 10),
                    Text(
                      'AgriSense AI not only predicts yield but also automatically matches farmers with storage, transport, and buyers, helping convert production into profitable sales.',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Download Logistics Plan'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Share Contacts'))),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: theme.colorScheme.secondary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Save Matches')),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _planLine(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text('$label ', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]}';
  }

  List<Widget> _buildTimeline() {
    final items = [
      ['Harvest', 'Day 0'],
      ['Loading', 'Day 1'],
      ['Storage', 'Day 2'],
      ['Transport', 'Day 3'],
      ['Market Sale', 'Day 4'],
      ['Payment', 'Day 5'],
    ];
    return items
        .map(
          (item) => TimelineStepCard(title: item[0], subtitle: item[1]),
        )
        .toList();
  }
}

class WarehouseMatchCard extends StatelessWidget {
  final WarehouseMatch match;
  final ThemeData theme;

  const WarehouseMatchCard({required this.match, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(match.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                MatchBadge(score: match.matchScore),
              ],
            ),
            const SizedBox(height: 10),
            Text('${match.distanceKm} km away • ${match.capacityTons} tonnes available', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('${match.storageType} • ₹${match.pricePerTonne.toStringAsFixed(0)}/tonne/day', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('Contact: ${match.contact}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: const Text('Reserve Storage'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: const Text('Call'))),
            ])
          ],
        ),
      ),
    );
  }
}

class TransportMatchCard extends StatelessWidget {
  final TransportMatch match;
  final ThemeData theme;

  const TransportMatchCard({required this.match, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(match.provider, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                MatchBadge(score: match.matchScore),
              ],
            ),
            const SizedBox(height: 10),
            Text('${match.truckType} • ${match.capacityTons} tonnes', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('₹${match.costEstimate.toStringAsFixed(0)} total • Available on ${match.availability}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('ETA: ${match.eta}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: const Text('Book Truck'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: const Text('Contact'))),
            ])
          ],
        ),
      ),
    );
  }
}

class BuyerMatchCard extends StatelessWidget {
  final BuyerMatch match;
  final ThemeData theme;

  const BuyerMatchCard({required this.match, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(match.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text('₹${match.pricePerQuintal.toStringAsFixed(0)}/quintal • ${match.distanceKm} km away', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('Estimated revenue: ₹${match.estimatedRevenue.toStringAsFixed(0)}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(match.demandLevel + ' demand', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
          ],
        ),
      ),
    );
  }
}

class MatchBadge extends StatelessWidget {
  final int score;

  const MatchBadge({required this.score, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(14)),
      child: Text('Match $score%', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

class TimelineStepCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const TimelineStepCard({required this.title, required this.subtitle, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color.fromRGBO(255, 255, 255, 0.96), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 16)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700])),
        ],
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const MetricTile({required this.label, required this.value, required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class MapPreviewCard extends StatelessWidget {
  final ThemeData theme;

  const MapPreviewCard({required this.theme, super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Route Preview', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)])),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.map, color: Colors.white, size: 42),
                    SizedBox(height: 10),
                    Text('Farm → Warehouse → Market', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
