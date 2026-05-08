import 'dart:ui';
import 'package:flutter/material.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen>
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

  final List<_VendorCard> _cards = const [
    _VendorCard(
      id: 'produce',
      icon: Icons.storefront_rounded,
      label: 'Available Produce',
      sublabel: 'Browse fresh listings',
      gradient: [Color(0xFFE65100), Color(0xFFFF8F00)],
      badge: '42 New',
    ),
    _VendorCard(
      id: 'farmers',
      icon: Icons.agriculture_rounded,
      label: 'Verified Farmers',
      sublabel: 'Direct from source',
      gradient: [Color(0xFF1A5C36), Color(0xFF2E9E60)],
      badge: 'Trusted',
    ),
    _VendorCard(
      id: 'quality',
      icon: Icons.verified_rounded,
      label: 'AI Quality Certificates',
      sublabel: 'AI-graded produce',
      gradient: [Color(0xFF1565C0), Color(0xFF1E88E5)],
      badge: 'AI Powered',
    ),
    _VendorCard(
      id: 'bulk',
      icon: Icons.inventory_2_rounded,
      label: 'Bulk Buying Lots',
      sublabel: 'Best price per kg',
      gradient: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
      badge: 'Save 20%',
    ),
    _VendorCard(
      id: 'request',
      icon: Icons.add_shopping_cart_rounded,
      label: 'Request Produce',
      sublabel: 'Post buying needs',
      gradient: [Color(0xFF00695C), Color(0xFF26A69A)],
      badge: 'Fast Match',
    ),
    _VendorCard(
      id: 'track',
      icon: Icons.gps_fixed_rounded,
      label: 'Track Delivery',
      sublabel: 'Live order status',
      gradient: [Color(0xFF37474F), Color(0xFF546E7A)],
      badge: 'Live',
    ),
    _VendorCard(
      id: 'impact',
      icon: Icons.favorite_rounded,
      label: 'Community Impact',
      sublabel: 'NGO & orphanage supply',
      gradient: [Color(0xFFAD1457), Color(0xFFE91E8C)],
      badge: '♥ Impact',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5EE),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4A1500), Color(0xFFB04000), Color(0xFFE87C2A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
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
                  _buildStatsStrip(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTopPickCard(),
                          const SizedBox(height: 26),
                          const Text(
                            'Marketplace Tools',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2A1500),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCardGrid(),
                          const SizedBox(height: 26),
                          _buildOrdersSection(),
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
            child: const Center(child: Text('🛒', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome, Vendor!',
                  style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  )),
              Text('Fresh Market India • Wholesaler',
                  style: TextStyle(
                    fontSize: 13, color: Color(0xFFFFCB9A), fontWeight: FontWeight.w500,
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
                  decoration: const BoxDecoration(color: Color(0xFFFF5252), shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsStrip() {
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
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('₹1.2L', 'This Month', '📦'),
                Container(width: 1, height: 36, color: Colors.white.withOpacity(0.20)),
                _buildStatItem('28', 'Active Orders', '🚛'),
                Container(width: 1, height: 36, color: Colors.white.withOpacity(0.20)),
                _buildStatItem('4.8★', 'Rating', '⭐'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, String emoji) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800,
            )),
        Text(label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.70), fontSize: 11, fontWeight: FontWeight.w500,
            )),
      ],
    );
  }

  Widget _buildTopPickCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5C36), Color(0xFF0A2518)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A5C36).withOpacity(0.30),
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
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Color(0xFFFFD875), size: 13),
                          SizedBox(width: 4),
                          Text('Top Pick Today',
                              style: TextStyle(
                                color: Color(0xFFFFD875), fontSize: 11, fontWeight: FontWeight.w700,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('Premium Tomatoes\nfrom Nashik, Grade A',
                    style: TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4,
                    )),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildInfoPill('₹28/kg', Icons.currency_rupee_rounded),
                    const SizedBox(width: 8),
                    _buildInfoPill('500 kg available', Icons.scale_outlined),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE87C2A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Order Now →',
                      style: TextStyle(
                        color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800,
                      )),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text('🍅', style: TextStyle(fontSize: 56)),
        ],
      ),
    );
  }

  Widget _buildInfoPill(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600,
              )),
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
      itemBuilder: (context, index) => _buildVendorCard(_cards[index], index),
    );
  }

  Widget _buildVendorCard(_VendorCard card, int index) {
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
                          color: Colors.white.withOpacity(0.70), fontSize: 12, fontWeight: FontWeight.w500,
                        )),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(card.badge,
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

  Widget _buildOrdersSection() {
    final orders = [
      ('🍅', 'Tomato — 200 kg', 'In Transit • ETA 2hrs', const Color(0xFFFBE9D8), const Color(0xFFE87C2A)),
      ('🧅', 'Onion — 500 kg', 'Delivered ✓', const Color(0xFFDCF0E4), const Color(0xFF1A5C36)),
      ('🥬', 'Spinach — 80 kg', 'Quality Check Pending', const Color(0xFFE8F4FF), const Color(0xFF1565C0)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Orders',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF2A1500))),
        const SizedBox(height: 14),
        ...orders.map((o) => _buildOrderTile(o.$1, o.$2, o.$3, o.$4, o.$5)),
      ],
    );
  }

  Widget _buildOrderTile(
    String emoji, String title, String status, Color bg, Color accent) {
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
                      fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2A1500),
                    )),
                const SizedBox(height: 3),
                Text(status,
                    style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600)),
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
      (Icons.inventory_2_rounded, 'Produce'),
      (Icons.add_circle_rounded, 'Request'),
      (Icons.gps_fixed_rounded, 'Track'),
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
                            colors: [Color(0xFFE87C2A), Color(0xFFD4610F)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE87C2A).withOpacity(0.40),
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
                              color: isSelected ? const Color(0xFFE87C2A) : Colors.grey[400], size: 24),
                          const SizedBox(height: 4),
                          Text(items[i].$2,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? const Color(0xFFE87C2A) : Colors.grey[400],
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

  void _showFeatureSheet(_VendorCard card) {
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
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2A1500))),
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

class _VendorCard {
  final String id;
  final IconData icon;
  final String label;
  final String sublabel;
  final List<Color> gradient;
  final String badge;

  const _VendorCard({
    required this.id,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.gradient,
    required this.badge,
  });
}
