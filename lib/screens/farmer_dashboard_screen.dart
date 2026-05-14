import 'dart:ui';
import 'package:flutter/material.dart';
import 'voice_assistant_screen.dart';
import 'ai_sell_hub_screen.dart';
import '../models/match_result.dart';
import '../services/match_service.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import '../services/notification_service.dart';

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
  int _matchTab = 0;
  late final Map<String, List<MatchResult>> _matches;
  int _unreadCount = 0;
  String _userName = 'Farmer';

  String _t(String k) => LanguageService.t(k);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _matches = MatchService.getMatchesForFarmer(
      farmerState: 'Bihar',
      farmerCrop: 'Maize',
      farmerQtyKg: 4000,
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
    final excellent = (_matches['buyers'] ?? []).where((m) => m.score >= 80).length
        + (_matches['logistics'] ?? []).where((m) => m.score >= 80).length;
    if (excellent > 0) {
      await NotificationService.notifyMatchesFound(excellentCount: excellent, role: 'farmer');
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
            const Text('🤖', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 12),
            const Text('AI Match Agent',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A2B22))),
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
                  backgroundColor: const Color(0xFF1A5C36), foregroundColor: Colors.white,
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

  String _greetingText() {
    final h = DateTime.now().hour;
    if (h < 12) return _t('good_morning');
    if (h < 17) return _t('good_afternoon');
    return _t('good_evening');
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
      id: 'ai-sell-hub',
      icon: Icons.handshake_rounded,
      label: 'AI Sell Hub',
      sublabel: 'Match with verified buyers and get approval',
      gradient: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
      tag: 'Firebase Powered',
      tagColor: Color(0xFF6A1B9A),
    ),
    _DashCard(
      id: 'my-requests',
      icon: Icons.history_rounded,
      label: 'My Sell Requests',
      sublabel: 'Track approval status',
      gradient: [Color(0xFF006064), Color(0xFF00838F)],
      tag: 'Track',
      tagColor: Color(0xFF006064),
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
    _DashCard(
      id: 'voice-assistant',
      icon: Icons.mic_rounded,
      label: 'Voice AI Assistant',
      sublabel: 'Ask, sell, negotiate, transport, subsidy & crop help',
      gradient: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
      tag: 'AI Chat',
      tagColor: Color(0xFF6A1B9A),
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
                          Text(_t('quick_actions'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A2B22),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCardGrid(),
                          const SizedBox(height: 26),
                          _buildOptimalMatches(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_greetingText()}, $_userName!',
                  style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  )),
              const Text('Bihar',
                  style: TextStyle(
                    fontSize: 13, color: Color(0xFFAAD4BC), fontWeight: FontWeight.w500,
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
                    child: Center(child: Text('$_unreadCount',
                        style: const TextStyle(fontSize: 6, color: Colors.white, fontWeight: FontWeight.w900))),
                  ),
                ),
              ],
            ),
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
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/market-prices'),
      child: Container(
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
    return InkWell(
      onTap: () {
        switch (card.id) {
          case 'upload':
            Navigator.pushNamed(context, '/upload-produce');
            break;
          case 'quality':
            Navigator.pushNamed(context, '/quality-check');
            break;
          case 'market':
            Navigator.pushNamed(context, '/market-prices');
            break;
          case 'ai-sell-hub':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiSellHubScreen()),
            );
            break;
          case 'my-requests':
            Navigator.pushNamed(context, '/farmer-my-requests');
            break;
          case 'coop':
            Navigator.pushNamed(context, '/micro-coop');
            break;
          case 'subsidy':
            Navigator.pushNamed(context, '/subsidy');
            break;
          case 'logistics':
            Navigator.pushNamed(context, '/logistics');
            break;
              case 'community':
            Navigator.pushNamed(context, '/community-impact');
            break;
          case 'voice-assistant':
            print('Voice AI Assistant card tapped');
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VoiceAssistantScreen()),
            );
            break;
          default:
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
                    Flexible(
                      child: Text(card.label,
                          style: const TextStyle(
                            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800,
                          )),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(card.sublabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.70),
                            fontSize: 11, fontWeight: FontWeight.w500,
                          )),
                    ),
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

  // ─── Optimal Matches ────────────────────────────────────────────────────

  Widget _buildOptimalMatches() {
    final buyers = _matches['buyers'] ?? [];
    final logistics = _matches['logistics'] ?? [];
    final currentList = _matchTab == 0 ? buyers : logistics;
    final topMatches = currentList.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🤝 Optimal Matches',
                style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A2B22),
                )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A5C36).withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${currentList.length} ${_t('found')}',
                style: const TextStyle(
                  color: Color(0xFF1A5C36), fontSize: 12, fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Tab selector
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
              _buildFarmerMatchTab(0, '${_t('buyers_tab')} (${buyers.length})', const Color(0xFFE87C2A)),
              _buildFarmerMatchTab(1, '${_t('logistics_tab')} (${logistics.length})', const Color(0xFF1E6FA8)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (topMatches.isEmpty)
          _buildEmptyMatches()
        else
          ...topMatches.asMap().entries.map((e) => _buildFarmerMatchCard(e.value, e.key)),
      ],
    );
  }

  Widget _buildFarmerMatchTab(int index, String label, Color activeColor) {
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

  Widget _buildFarmerMatchCard(MatchResult match, int index) {
    final scoreColor = match.score >= 80
        ? const Color(0xFF1A5C36)
        : match.score >= 60
            ? const Color(0xFFE87C2A)
            : Colors.redAccent;
    final roleEmoji = match.role == 'buyer' ? '🛒' : '🚚';
    final roleColor = match.role == 'buyer' ? const Color(0xFFE87C2A) : const Color(0xFF1E6FA8);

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
                                  fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A2B22),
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
                    color: const Color(0xFFDCF0E4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(match.tag,
                      style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1A5C36),
                      )),
                ),
                Text('Score: ${match.score}/100',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scoreColor)),
                GestureDetector(
                  onTap: () => _showFarmerContactSheet(match),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A5C36), Color(0xFF2E7D52)],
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

  Widget _buildEmptyMatches() {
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

  void _showFarmerContactSheet(MatchResult match) {
    final roleEmoji = match.role == 'buyer' ? '🛒' : '🚚';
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
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A2B22))),
            const SizedBox(height: 6),
            Text(match.detail, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDCF0E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Match Score: ${match.score}/100 • ${match.scoreLabel}',
                  style: const TextStyle(color: Color(0xFF1A5C36), fontWeight: FontWeight.w700)),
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
                        color: const Color(0xFF1A5C36),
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

  // ─── Recent Activity ──────────────────────────────────────────────────────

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
      (Icons.home_rounded, _t('home')),
      (Icons.bar_chart_rounded, _t('prices')),
      (Icons.add_circle_rounded, _t('upload')),
      (Icons.group_rounded, _t('coops')),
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
                      // Home — pop everything back to this dashboard
                      Navigator.of(context).popUntil(
                          (route) => route.settings.name == '/farmer-dashboard' || route.isFirst);
                      setState(() => _selectedIndex = 0);
                      break;
                    case 1:
                      Navigator.pushNamed(context, '/market-prices');
                      break;
                    case 2:
                      Navigator.pushNamed(context, '/upload-produce');
                      break;
                    case 3:
                      Navigator.pushNamed(context, '/micro-coop');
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
