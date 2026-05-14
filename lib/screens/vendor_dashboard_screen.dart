import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/match_result.dart';
import '../services/match_service.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import '../services/notification_service.dart';
import 'ai_buy_hub_screen.dart';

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
  int _matchTab = 0;
  late final Map<String, List<MatchResult>> _matches;
  int _unreadCount = 0;
  String _userName = 'Buyer';

  String _t(String k) => LanguageService.t(k);
  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return _t('good_morning');
    if (h < 17) return _t('good_afternoon');
    return _t('good_evening');
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _matches = MatchService.getMatchesForBuyer(
      buyerState: 'Maharashtra',
      buyerCrop: 'Tomato',
      buyerQtyKg: 500,
    );
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleMatchPopup());
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getSavedName();
    final count = await NotificationService.unreadCount();
    if (mounted) setState(() { _userName = name; _unreadCount = count; });
  }

  Future<void> _scheduleMatchPopup() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final excellent = (_matches['farmers'] ?? []).where((m) => m.score >= 80).length
        + (_matches['logistics'] ?? []).where((m) => m.score >= 80).length;
    if (excellent > 0) {
      await NotificationService.notifyMatchesFound(excellentCount: excellent, role: 'vendor');
      if (mounted) _showMatchPopup(excellent);
    }
  }

  void _showMatchPopup(int count) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎉', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 12),
            Text(_t('new_match'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2A1500))),
            const SizedBox(height: 8),
            Text('$count ${_t('excellent_matches')}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(_t('dismiss'), style: TextStyle(color: Colors.grey[500])),
              )),
              Expanded(child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE87C2A), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/notifications');
                },
                child: Text(_t('view_notifications')),
              )),
            ]),
          ]),
        ),
      ),
    );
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
      id: 'sell-requests',
      icon: Icons.assignment_turned_in_rounded,
      label: 'Sell Requests',
      sublabel: 'Approve farmer requests',
      gradient: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
      badge: 'Pending',
    ),
    _VendorCard(
      id: 'ai-buy-hub',
      icon: Icons.shopping_cart_rounded,
      label: 'AI Buy Hub',
      sublabel: 'Find best farmers & negotiate smart prices',
      gradient: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
      badge: 'Firebase Powered',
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
                          Text(_t('marketplace_tools'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2A1500),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCardGrid(),
                          const SizedBox(height: 26),
                          _buildOptimalMatchesVendor(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_greeting()}, $_userName!',
                  style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  )),
              Text(_t('buyer'),
                  style: const TextStyle(
                    fontSize: 13, color: Color(0xFFFFCB9A), fontWeight: FontWeight.w500,
                  )),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () async {
              await Navigator.pushNamed(context, '/notifications');
              final count = await NotificationService.unreadCount();
              if (mounted) setState(() => _unreadCount = count);
            },
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                ),
                if (_unreadCount > 0) Positioned(
                  top: 6, right: 6,
                  child: Container(
                    width: 10, height: 10,
                    decoration: const BoxDecoration(color: Color(0xFFFF5252), shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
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
    return InkWell(
      onTap: () {
        switch (card.id) {
          case 'produce':
            Navigator.pushNamed(context, '/market-prices');
            break;
          case 'farmers':
            Navigator.pushNamed(context, '/farmer-profile');
            break;
          case 'quality':
            Navigator.pushNamed(context, '/quality-check');
            break;
          case 'bulk':
            Navigator.pushNamed(context, '/market-prices');
            break;
          case 'request':
            Navigator.pushNamed(context, '/upload-produce');
            break;
          case 'sell-requests':
            Navigator.pushNamed(context, '/vendor-sell-requests');
            break;
          case 'ai-buy-hub':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiBuyHubScreen()),
            );
            break;
          case 'track':
            Navigator.pushNamed(context, '/logistics');
            break;
          case 'impact':
            Navigator.pushNamed(context, '/community-impact');
            break;
          default:
            _showFeatureSheet(card);
            break;
        }
      },
      borderRadius: BorderRadius.circular(22),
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

  // ─── Optimal Matches ────────────────────────────────────────────────────

  Widget _buildOptimalMatchesVendor() {
    final farmers = _matches['farmers'] ?? [];
    final logistics = _matches['logistics'] ?? [];
    final currentList = _matchTab == 0 ? farmers : logistics;
    final topMatches = currentList.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🤝 Optimal Matches',
                style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF2A1500),
                )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE87C2A).withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${currentList.length} found',
                style: const TextStyle(
                  color: Color(0xFFE87C2A), fontSize: 12, fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              _buildVendorMatchTab(0, '🌾 Farmers (${farmers.length})', const Color(0xFF1A5C36)),
              _buildVendorMatchTab(1, '🚚 Logistics (${logistics.length})', const Color(0xFF1E6FA8)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (topMatches.isEmpty)
          _buildVendorEmptyMatches()
        else
          ...topMatches.asMap().entries.map((e) => _buildVendorMatchCard(e.value, e.key)),
      ],
    );
  }

  Widget _buildVendorMatchTab(int index, String label, Color activeColor) {
    final isActive = _matchTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _matchTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isActive ? Colors.white : Colors.grey[500],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVendorMatchCard(MatchResult match, int index) {
    final scoreColor = match.score >= 80
        ? const Color(0xFF1A5C36)
        : match.score >= 60
            ? const Color(0xFFE87C2A)
            : Colors.redAccent;
    final roleEmoji = match.role == 'farmer' ? '🌾' : '🚚';
    final roleColor = match.role == 'farmer' ? const Color(0xFF1A5C36) : const Color(0xFF1E6FA8);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + index * 80),
      curve: Curves.easeOutBack,
      builder: (_, val, child) => Transform.scale(scale: val, child: child),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: roleColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: Text(roleEmoji, style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(match.name,
                                style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF2A1500),
                                )),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: scoreColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(match.scoreLabel,
                                style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700, color: scoreColor,
                                )),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${match.state} • ${match.detail}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: match.score / 100),
                duration: Duration(milliseconds: 600 + index * 100),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => LinearProgressIndicator(
                  value: val,
                  minHeight: 6,
                  backgroundColor: Colors.grey[100],
                  valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE9D8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(match.tag,
                      style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB25210),
                      )),
                ),
                Text('Score: ${match.score}/100',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scoreColor)),
                GestureDetector(
                  onTap: () => _showVendorContactSheet(match),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE87C2A), Color(0xFFD4610F)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('Connect',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorEmptyMatches() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'No matches yet. Complete your profile\nto get better recommendations.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showVendorContactSheet(MatchResult match) {
    final roleEmoji = match.role == 'farmer' ? '🌾' : '🚚';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 22),
            Text('$roleEmoji ${match.name}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2A1500))),
            const SizedBox(height: 6),
            Text(match.detail, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFBE9D8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Match Score: ${match.score}/100 • ${match.scoreLabel}',
                  style: const TextStyle(color: Color(0xFFE87C2A), fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE87C2A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.call_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Call Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('WhatsApp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ─── Orders Section ──────────────────────────────────────────────────────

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
      (Icons.home_rounded, _t('home')),
      (Icons.inventory_2_rounded, _t('nav_produce')),
      (Icons.add_circle_rounded, _t('nav_request')),
      (Icons.gps_fixed_rounded, _t('nav_track')),
      (Icons.person_rounded, _t('profile')),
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
                onTap: () {
                  setState(() => _selectedIndex = i);
                  switch (i) {
                    case 0:
                      Navigator.of(context).popUntil(
                          (route) => route.settings.name == '/vendor-dashboard' || route.isFirst);
                      break;
                    case 1:
                      Navigator.pushNamed(context, '/market-prices');
                      break;
                    case 2:
                      Navigator.pushNamed(context, '/upload-produce');
                      break;
                    case 3:
                      Navigator.pushNamed(context, '/logistics');
                      break;
                    case 4:
                      Navigator.pushNamed(context, '/profile');
                      break;
                  }
                },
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
