import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/logistics_match.dart';
import '../services/logistics_match_service.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import '../services/notification_service.dart';

class LogisticsDashboardScreen extends StatefulWidget {
  const LogisticsDashboardScreen({super.key});

  @override
  State<LogisticsDashboardScreen> createState() => _LogisticsDashboardScreenState();
}

class _LogisticsDashboardScreenState extends State<LogisticsDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  int _selectedIndex = 0;
  int _matchTab = 0;
  Map<String, List<LogisticsMatch>> _matches = {'farmers': [], 'buyers': []};
  bool _isLoadingMatches = true;
  int _unreadCount = 0;
  String _userName = 'Provider';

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
    _loadMatches();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getSavedName();
    final count = await NotificationService.unreadCount();
    if (mounted) setState(() { _userName = name; _unreadCount = count; });
  }

  Future<void> _loadMatches() async {
    if (!mounted) return;
    setState(() => _isLoadingMatches = true);
    final farmers = await LogisticsMatchService.fetchFarmerMatches(
      providerState: 'Bihar',
      providerCapacityTons: 5.0,
    );
    final buyers = await LogisticsMatchService.fetchBuyerMatches(
      providerState: 'Bihar',
      providerCapacityTons: 5.0,
    );
    if (!mounted) return;
    setState(() {
      _matches = {
        'farmers': farmers,
        'buyers': buyers,
      };
      _isLoadingMatches = false;
    });
    _scheduleMatchPopup();
  }

  Future<void> _scheduleMatchPopup() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final excellent = (_matches['farmers'] ?? []).where((m) => m.score >= 80).length
        + (_matches['buyers'] ?? []).where((m) => m.score >= 80).length;
    if (excellent > 0) {
      await NotificationService.notifyMatchesFound(excellentCount: excellent, role: 'logistics');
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
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0D3D6B))),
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
                  backgroundColor: const Color(0xFF1E6FA8), foregroundColor: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            // Header background
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D3D6B), Color(0xFF1E6FA8), Color(0xFF2E88C5)],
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
                          _buildEarningsCard(),
                          const SizedBox(height: 26),
                          _buildOptimalMatches(),
                          const SizedBox(height: 26),
                          _buildActiveBookings(),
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
                colors: [Color(0xFF5BA8D4), Color(0xFF2E88C5)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5BA8D4).withOpacity(0.40),
                  blurRadius: 16, spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(child: Text('🚚', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_greeting()}, $_userName!',
                  style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                  )),
              Text('${_t('logistics_provider')} • Bihar',
                  style: const TextStyle(
                    fontSize: 13, color: Color(0xFFB0D4F0), fontWeight: FontWeight.w500,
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
                _buildStatItem('₹18,400', 'This Month', '💰'),
                Container(width: 1, height: 36, color: Colors.white.withOpacity(0.20)),
                _buildStatItem('12', 'Trips Done', '🚛'),
                Container(width: 1, height: 36, color: Colors.white.withOpacity(0.20)),
                _buildStatItem('4.6★', 'Rating', '⭐'),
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
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.70), fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildEarningsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D3D6B), Color(0xFF1E6FA8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E6FA8).withOpacity(0.30),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, color: Color(0xFFFFD875), size: 14),
                      SizedBox(width: 4),
                      Text('New Load Available',
                          style: TextStyle(
                            color: Color(0xFFFFD875), fontSize: 12, fontWeight: FontWeight.w700,
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '3 farmers need transport\nnear Bihar today',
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
                  child: const Text('View Matches →',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text('🚛', style: TextStyle(fontSize: 52)),
        ],
      ),
    );
  }

  Widget _buildOptimalMatches() {
    final farmers = _matches['farmers'] ?? [];
    final buyers = _matches['buyers'] ?? [];
    final currentList = _matchTab == 0 ? farmers : buyers;
    final topMatches = currentList.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🤝 Optimal Matches',
                style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0D3D6B),
                )),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E6FA8).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${currentList.length} found',
                    style: const TextStyle(
                      color: Color(0xFF1E6FA8), fontSize: 12, fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _loadMatches,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                    ),
                    child: const Icon(Icons.refresh_rounded, size: 18, color: Color(0xFF1E6FA8)),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Tab bar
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
              _buildMatchTab(0, '🌾 Farmers (${farmers.length})', const Color(0xFF1A5C36)),
              _buildMatchTab(1, '🛒 Buyers (${buyers.length})', const Color(0xFFE87C2A)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_isLoadingMatches)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: CircularProgressIndicator(color: Color(0xFF1E6FA8)),
          ))
        else if (topMatches.isEmpty)
          _buildEmptyMatches()
        else
          ...topMatches.asMap().entries.map((entry) => _buildMatchCard(entry.value, entry.key)),
      ],
    );
  }

  Widget _buildMatchTab(int index, String label, Color activeColor) {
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

  Widget _buildMatchCard(LogisticsMatch match, int index) {
    final scoreColor = match.score >= 80
        ? const Color(0xFF1A5C36)
        : match.score >= 60
            ? const Color(0xFFE87C2A)
            : Colors.redAccent;

    final roleIcon = match.roleType == 'farmer' ? '🌾' : '🛒';
    final roleColor = match.roleType == 'farmer' ? const Color(0xFF1A5C36) : const Color(0xFFE87C2A);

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
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 14, offset: const Offset(0, 4)),
          ],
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
                  child: Center(child: Text(roleIcon, style: const TextStyle(fontSize: 22))),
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
                                  fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0D3D6B),
                                )),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: scoreColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(match.ratingLabel,
                                style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700, color: scoreColor,
                                )),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${match.location} • ${match.requirementText}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Text(match.matchReason,
                          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Score bar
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
                    color: const Color(0xFFF0F7FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(match.crop,
                      style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1E6FA8),
                      )),
                ),
                Text('Score: ${match.score}/100',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scoreColor)),
                GestureDetector(
                  onTap: () => _showContactSheet(match),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E6FA8), Color(0xFF2E88C5)],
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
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

  Widget _buildActiveBookings() {
    final bookings = [
      ('🌾', 'Rajnish Kumar', 'Wheat — 2,000 kg', 'Bihar → Delhi', const Color(0xFFDCF0E4), const Color(0xFF1A5C36)),
      ('🍅', 'Fresh Mart India', 'Tomato — 500 kg', 'Nashik → Mumbai', const Color(0xFFFBE9D8), const Color(0xFFE87C2A)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Active Bookings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0D3D6B))),
        const SizedBox(height: 14),
        ...bookings.map((b) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: b.$5, borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text(b.$1, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.$2, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0D3D6B))),
                    Text(b.$3, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.route_rounded, color: b.$6, size: 12),
                        const SizedBox(width: 4),
                        Text(b.$4, style: TextStyle(fontSize: 11, color: b.$6, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: b.$6, size: 20),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (Icons.home_rounded, _t('home')),
      (Icons.handshake_rounded, _t('matches')),
      (Icons.add_circle_rounded, _t('request')),
      (Icons.list_alt_rounded, _t('bookings')),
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
                  if (i == 0) {
                    Navigator.of(context).popUntil(
                        (route) => route.settings.name == '/logistics-dashboard' || route.isFirst);
                  } else if (i == 4) {
                    Navigator.pushNamed(context, '/profile');
                  }
                },
                child: isCenter
                    ? Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E6FA8), Color(0xFF2E88C5)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1E6FA8).withOpacity(0.40),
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
                              color: isSelected ? const Color(0xFF1E6FA8) : Colors.grey[400],
                              size: 24),
                          const SizedBox(height: 4),
                          Text(items[i].$2,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? const Color(0xFF1E6FA8) : Colors.grey[400],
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

  void _showContactSheet(LogisticsMatch match) {
    final roleEmoji = match.roleType == 'farmer' ? '🌾' : '🛒';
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
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0D3D6B))),
            const SizedBox(height: 6),
            Text(match.requirementText, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Match Score: ${match.score}/100 • ${match.ratingLabel}',
                  style: const TextStyle(color: Color(0xFF1E6FA8), fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _contactButton(
                    icon: Icons.call_rounded,
                    label: 'Call Now',
                    color: const Color(0xFF1A5C36),
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _contactButton(
                    icon: Icons.chat_bubble_rounded,
                    label: 'WhatsApp',
                    color: const Color(0xFF1E6FA8),
                    onTap: () => Navigator.pop(context),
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

  Widget _contactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

