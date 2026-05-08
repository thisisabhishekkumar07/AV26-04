import 'dart:ui';
import 'package:flutter/material.dart';

class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  final List<_DashCard> _cards = const [
    _DashCard(
      id: 'upload',
      icon: Icons.cloud_upload_rounded,
      label: 'Upload Produce',
      sublabel: 'List your harvest',
      gradient: [Color(0xFF1A5C36), Color(0xFF2E9E60)],
      tag: 'Active',
      tagColor: Color(0xFF12A055),
    ),
    _DashCard(
      id: 'quality',
      icon: Icons.biotech_rounded,
      label: 'AI Quality Check',
      sublabel: 'Get AI grading',
      gradient: [Color(0xFF1565C0), Color(0xFF42A5F5)],
      tag: 'AI Powered',
      tagColor: Color(0xFF1565C0),
    ),
    _DashCard(
      id: 'market',
      icon: Icons.trending_up_rounded,
      label: 'Market Prices',
      sublabel: 'Live mandi rates',
      gradient: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
      tag: 'Live',
      tagColor: Color(0xFF6A1B9A),
    ),
    _DashCard(
      id: 'coop',
      icon: Icons.groups_rounded,
      label: 'Micro-Coop Matching',
      sublabel: 'Join cooperatives',
      gradient: [Color(0xFFE65100), Color(0xFFFF8F00)],
      tag: 'New',
      tagColor: Color(0xFFE65100),
    ),
    _DashCard(
      id: 'subsidy',
      icon: Icons.account_balance_rounded,
      label: 'Subsidy Finder',
      sublabel: 'Govt schemes for you',
      gradient: [Color(0xFF00695C), Color(0xFF26A69A)],
      tag: 'Updated',
      tagColor: Color(0xFF00695C),
    ),
    _DashCard(
      id: 'logistics',
      icon: Icons.local_shipping_rounded,
      label: 'Logistics Help',
      sublabel: 'Book transport',
      gradient: [Color(0xFF37474F), Color(0xFF78909C)],
      tag: 'Available',
      tagColor: Color(0xFF37474F),
    ),
    _DashCard(
      id: 'community',
      icon: Icons.volunteer_activism_rounded,
      label: 'Community Supply',
      sublabel: 'Donate surplus',
      gradient: [Color(0xFFAD1457), Color(0xFFE91E8C)],
      tag: 'Impact',
      tagColor: Color(0xFFAD1457),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            // Background header
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0A2518), Color(0xFF1A5C36), Color(0xFF2E7D52)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            // Decorative circle
            Positioned(
              top: -60, right: -60,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  _buildWeatherStrip(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAIInsightCard(),
                          const SizedBox(height: 26),
                          const Text(
                            'Quick Actions',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A2B22),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCardGrid(),
                          const SizedBox(height: 26),
                          _buildRecentActivity(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD56D), Color(0xFFE69B2D)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD56D).withOpacity(0.40),
                  blurRadius: 16, spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Text('🌾', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning, Farmer!',
                  style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  )),
              Text('Rajesh Kumar • Rampur, UP',
                  style: TextStyle(
                    fontSize: 13, color: Color(0xFFAAD4BC), fontWeight: FontWeight.w500,
                  )),
            ],
          ),
          const Spacer(),
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
              ),
              Positioned(
                top: 8, right: 8,
                child: Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5252), shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherStrip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.20)),
            ),
            child: Row(
              children: [
                const Text('☀️', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('32°C — Sunny',
                        style: TextStyle(
                          color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700,
                        )),
                    Text('Good day for harvesting',
                        style: TextStyle(
                          color: Color(0xFFBBDECA), fontSize: 12, fontWeight: FontWeight.w500,
                        )),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD875).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Wheat Season',
                      style: TextStyle(
                        color: Color(0xFFFFE9A0), fontSize: 12, fontWeight: FontWeight.w700,
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIInsightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.30),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Color(0xFFFFD875), size: 14),
                          SizedBox(width: 4),
                          Text('AI Insight',
                              style: TextStyle(
                                color: Color(0xFFFFD875), fontSize: 12, fontWeight: FontWeight.w700,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tomato prices rising 18% this week in Delhi Mandi. Best time to sell!',
                  style: TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('View Market →',
                      style: TextStyle(
                        color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700,
                      )),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text('📈', style: TextStyle(fontSize: 52)),
        ],
      ),
    );
  }

  Widget _buildCardGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.05,
      ),
      itemCount: _cards.length,
      itemBuilder: (context, index) => _buildDashCard(_cards[index], index),
    );
  }

  Widget _buildDashCard(_DashCard card, int index) {
    return GestureDetector(
      onTap: () => _showFeatureSheet(card),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 400 + index * 80),
        curve: Curves.easeOutBack,
        builder: (context, val, child) => Transform.scale(scale: val, child: child),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: card.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: card.gradient.first.withOpacity(0.30),
                blurRadius: 16, offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: -20, right: -20,
                child: Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(card.icon, color: Colors.white, size: 24),
                    ),
                    const Spacer(),
                    Text(card.label,
                        style: const TextStyle(
                          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800,
                        )),
                    const SizedBox(height: 4),
                    Text(card.sublabel,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.70),
                          fontSize: 12, fontWeight: FontWeight.w500,
                        )),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(card.tag,
                          style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700,
                          )),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    final items = [
      ('🌽', 'Maize listing approved', '2 mins ago', const Color(0xFFDCF0E4), const Color(0xFF1A5C36)),
      ('💰', 'Payment ₹4,200 received', '1 hour ago', const Color(0xFFE8F4FF), const Color(0xFF1565C0)),
      ('🚛', 'Transport booked for tomorrow', '3 hours ago', const Color(0xFFFFF3E0), const Color(0xFFE65100)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Activity',
            style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A2B22),
            )),
        const SizedBox(height: 14),
        ...items.map((item) => _buildActivityTile(
          item.$1, item.$2, item.$3, item.$4, item.$5,
        )),
      ],
    );
  }

  Widget _buildActivityTile(
    String emoji, String title, String time, Color bg, Color accent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A2B22),
                    )),
                const SizedBox(height: 3),
                Text(time,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: accent, size: 20),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (Icons.home_rounded, 'Home'),
      (Icons.bar_chart_rounded, 'Prices'),
      (Icons.add_circle_rounded, 'Upload'),
      (Icons.group_rounded, 'Co-ops'),
      (Icons.person_rounded, 'Profile'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final isSelected = i == _selectedIndex;
              final isCenter = i == 2;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: isCenter
                    ? Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A5C36), Color(0xFF2E9E60)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1A5C36).withOpacity(0.40),
                              blurRadius: 16, offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(items[i].$1, color: Colors.white, size: 26),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(items[i].$1,
                              color: isSelected ? const Color(0xFF1A5C36) : Colors.grey[400],
                              size: 24),
                          const SizedBox(height: 4),
                          Text(items[i].$2,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? const Color(0xFF1A5C36) : Colors.grey[400],
                              )),
                        ],
                      ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showFeatureSheet(_DashCard card) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: card.gradient),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(color: card.gradient.first.withOpacity(0.30), blurRadius: 18, offset: const Offset(0, 8)),
                ],
              ),
              child: Icon(card.icon, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 18),
            Text(card.label,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A2B22))),
            const SizedBox(height: 8),
            Text(card.sublabel,
                style: TextStyle(fontSize: 15, color: Colors.grey[500], fontWeight: FontWeight.w500)),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: card.gradient.first,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: const Text('Open Feature',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DashCard {
  final String id;
  final IconData icon;
  final String label;
  final String sublabel;
  final List<Color> gradient;
  final String tag;
  final Color tagColor;

  const _DashCard({
    required this.id,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.gradient,
    required this.tag,
    required this.tagColor,
  });
}
