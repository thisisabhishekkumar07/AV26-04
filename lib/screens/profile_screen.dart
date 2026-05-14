import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import 'sell_requests_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '';
  String _phone = '';
  String _role = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await AuthService.getSavedName();
    final phone = await AuthService.getSavedPhone() ?? '';
    final role = await AuthService.getSavedRole() ?? '';
    if (mounted) setState(() {
      _name = name; _phone = phone; _role = role; _loading = false;
    });
  }

  String _t(String k) => LanguageService.t(k);
  String get _lang => LanguageService.current;

  Color get _roleColor => _role == 'farmer'
      ? const Color(0xFF1A5C36)
      : _role == 'logistics'
          ? const Color(0xFF1E6FA8)
          : const Color(0xFFE87C2A);

  String get _roleEmoji => _role == 'farmer' ? '🌾' : _role == 'logistics' ? '🚚' : '🛒';
  String get _roleLabel => _role == 'farmer'
      ? _t('farmer') : _role == 'logistics' ? _t('logistics') : _t('buyer');

  LinearGradient get _roleGradient => _role == 'farmer'
      ? const LinearGradient(colors: [Color(0xFF0E3320), Color(0xFF1A5C36)])
      : _role == 'logistics'
          ? const LinearGradient(colors: [Color(0xFF0D3D6B), Color(0xFF1E6FA8)])
          : const LinearGradient(colors: [Color(0xFFD4610F), Color(0xFFE87C2A)]);

  String get _initials {
    if (_name.isEmpty) return '?';
    final parts = _name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return _name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(children: [
              // Header gradient
              Positioned(
                top: 0, left: 0, right: 0, height: 200,
                child: Container(
                  decoration: BoxDecoration(gradient: _roleGradient),
                ),
              ),
              SafeArea(child: Column(children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                    const Spacer(),
                    Text(_t('your_profile'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                    const Spacer(),
                    const SizedBox(width: 40),
                  ]),
                ),
                // Avatar card
                const SizedBox(height: 20),
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    gradient: _roleGradient,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: _roleColor.withValues(alpha: 0.40), blurRadius: 20, spreadRadius: 2)],
                  ),
                  child: Center(child: Text(_initials,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white))),
                ),
                const SizedBox(height: 12),
                Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('$_roleEmoji $_roleLabel',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
                const SizedBox(height: 24),
                // Cards
                Expanded(child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: [
                    _infoCard(),
                    const SizedBox(height: 16),
                    _languageCard(),
                    const SizedBox(height: 16),
                    if (_role == 'farmer' || _role == 'vendor') _sellRequestsCard(),
                    const SizedBox(height: 16),
                    if (_role == 'vendor') _purchaseRequestsCard(),
                    const SizedBox(height: 16),
                    _logoutCard(),
                    const SizedBox(height: 32),
                  ]),
                )),
              ])),
            ]),
    );
  }

  Widget _infoCard() {
    return _card(
      title: _t('personal_info'),
      icon: Icons.person_rounded,
      children: [
        _infoRow(Icons.badge_rounded, _t('name'), _name),
        const Divider(height: 24),
        _infoRow(Icons.phone_rounded, _t('phone'), '+91 $_phone'),
        const Divider(height: 24),
        _infoRow(Icons.work_rounded, _t('role'), '$_roleEmoji $_roleLabel'),
      ],
    );
  }

  Widget _languageCard() {
    final Map<String, String> langs = {
      'en': 'English',
      'hi': 'हिंदी',
      'ta': 'தமிழ்',
      'te': 'తెలుగు',
      'bn': 'বাংলা',
      'mr': 'मराठी',
    };
    return _card(
      title: _t('app_language'),
      icon: Icons.language_rounded,
      children: [
        Wrap(
          spacing: 12, runSpacing: 12,
          children: langs.entries.map((e) => SizedBox(
            width: (MediaQuery.of(context).size.width - 92) / 2,
            child: _langBtn(e.key, e.value),
          )).toList(),
        ),
      ],
    );
  }

  Widget _langBtn(String lang, String label) {
    final selected = _lang == lang;
    return GestureDetector(
      onTap: () async {
        await LanguageService.set(lang);
        setState(() {});
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _roleColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _roleColor : Colors.grey[200]!, width: 1.5),
        ),
        child: Center(child: Text(label,
            style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.grey[600],
            ))),
      ),
    );
  }

  Widget _logoutCard() {
    return GestureDetector(
      onTap: _confirmLogout,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
          ),
          const SizedBox(width: 14),
          Text(_t('logout'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.redAccent)),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: Colors.redAccent),
        ]),
      ),
    );
  }

  Widget _sellRequestsCard() {
    final isFarmer = _role == 'farmer';
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SellRequestsScreen(isFarmer: isFarmer))),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _roleColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
            child: Icon(isFarmer ? Icons.sell_rounded : Icons.inventory_rounded, color: _roleColor, size: 22),
          ),
          const SizedBox(width: 14),
          Text(isFarmer ? 'My Sell Requests' : 'Incoming Sell Requests',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _roleColor)),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, color: _roleColor),
        ]),
      ),
    );
  }

  Widget _purchaseRequestsCard() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/buyer-purchase-requests'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _roleColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.shopping_cart_rounded, color: Color(0xFFE87C2A), size: 22),
          ),
          const SizedBox(width: 14),
          const Text('My Purchase Requests',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFE87C2A))),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFE87C2A)),
        ]),
      ),
    );
  }

  Widget _card({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: _roleColor, size: 20),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _roleColor)),
        ]),
        const SizedBox(height: 16),
        ...children,
      ]),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, color: Colors.grey[400], size: 18),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A2B22))),
      ]),
    ]);
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_t('confirm_logout'), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(_t('logout_msg')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await AuthService.clearSession();
              if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
            },
            child: Text(_t('yes_logout')),
          ),
        ],
      ),
    );
  }
}
