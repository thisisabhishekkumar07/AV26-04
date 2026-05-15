import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _loading = false;
  String _errorMsg = '';

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  String _t(String k) => LanguageService.t(k);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _fadeIn  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMsg = _t('required'));
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = '';
    });

    await Future.delayed(const Duration(milliseconds: 600));
    await AuthService.saveSession(
      role: 'farmer',
      phone: phone,
      name: name,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/farmer-dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.languageNotifier,
      builder: (_, __, ___) => Scaffold(
        body: Stack(children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF0E3320), Color(0xFF1A5C36), Color(0xFF2E7D52), Color(0xFF4A9B6F)],
                stops: [0.0, 0.38, 0.68, 1.0],
              ),
            ),
          ),
          // Decorative circles
          Positioned(top: -60, right: -60,
              child: _circle(240, Colors.white.withValues(alpha: 0.05))),
          Positioned(bottom: -80, left: -80,
              child: _circle(300, const Color(0xFFFFD875).withValues(alpha: 0.08))),
          // Language toggle (top right)
          SafeArea(child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildLangToggle(),
            ),
          )),
          // Logo
          Positioned(
            top: MediaQuery.of(context).size.height * 0.07,
            left: 0, right: 0,
            child: Center(child: Column(children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFFFFD56D), Color(0xFFE69B2D)]),
                  boxShadow: [BoxShadow(color: const Color(0xFFFFD56D).withValues(alpha: 0.35), blurRadius: 28, spreadRadius: 4)],
                ),
                child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 14),
              Text(_t('app_name'),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
              const SizedBox(height: 6),
              Text(_t('tagline'),
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.72), fontWeight: FontWeight.w500)),
            ])),
          ),
          // Login card
          Align(
            alignment: Alignment.bottomCenter,
            child: FadeTransition(opacity: _fadeIn,
              child: SlideTransition(position: _slideIn,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                  child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(28, 30, 28, MediaQuery.of(context).padding.bottom + 32),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.97),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 40, offset: const Offset(0, -8))],
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Center(child: Container(width: 48, height: 5,
                            decoration: BoxDecoration(color: const Color(0xFFDDE4DC), borderRadius: BorderRadius.circular(8)))),
                        const SizedBox(height: 24),
                        Text(_t('welcome'),
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF0E3320))),
                        const SizedBox(height: 6),
                        Text(
                          'Login as Farmer',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 24),
                        _buildNameField(),
                        const SizedBox(height: 18),
                        _label('Phone (optional)'),
                        const SizedBox(height: 8),
                        _phoneField(),
                        if (_errorMsg.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildError(),
                        ],
                        const SizedBox(height: 20),
                        _primaryBtn(
                          label: _loading ? _t('continue_btn') : _t('continue_btn'),
                          onTap: _loading ? null : _submitLogin,
                          loading: _loading,
                        ),
                        const SizedBox(height: 16),
                        Center(child: Text(_t('terms'),
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: Colors.grey[400]))),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildNameField() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(_t('your_name')),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF3F7F4), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD4E6DA), width: 1.5),
        ),
        child: TextField(
          controller: _nameCtrl,
          keyboardType: TextInputType.name,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9 .'-]"))],
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0E3320)),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: _t('name_hint'),
            hintStyle: const TextStyle(color: Color(0xFFAABBB5)),
            prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF1A5C36)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    ]);
  }

  Widget _buildLangToggle() {
    final cur = LanguageService.current;
    final Map<String, String> langs = {
      'en': 'English',
      'hi': 'हिंदी',
      'ta': 'தமிழ்',
      'te': 'తెలుగు',
      'bn': 'বাংলা',
      'mr': 'मराठी',
    };
    
    return GestureDetector(
      onTap: () => _showLanguagePicker(langs),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(langs[cur] ?? 'English', 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(Map<String, String> langs) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Select Language', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A2B22))),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: langs.entries.map((e) => GestureDetector(
                onTap: () async {
                  await LanguageService.set(e.key);
                  Navigator.pop(ctx);
                  setState(() {});
                },
                child: Container(
                  width: (MediaQuery.of(context).size.width - 72) / 2,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: LanguageService.current == e.key ? const Color(0xFFE8F5EC) : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LanguageService.current == e.key ? const Color(0xFF1A5C36) : Colors.transparent, width: 2),
                  ),
                  child: Center(child: Text(e.value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: LanguageService.current == e.key ? const Color(0xFF1A5C36) : Colors.black87))),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }


  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2A4C38), letterSpacing: 0.3));

  Widget _phoneField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F4), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4E6DA), width: 1.5),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(border: Border(right: BorderSide(color: Color(0xFFD4E6DA), width: 1.5))),
          child: const Text('🇮🇳  +91',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A5C36))),
        ),
        Expanded(child: TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0E3320)),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: '9876543210',
            hintStyle: const TextStyle(color: Color(0xFFAABBB5)),
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        )),
      ]),
    );
  }

  Widget _primaryBtn({required String label, required VoidCallback? onTap, bool loading = false}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity, height: 58,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? const LinearGradient(colors: [Color(0xFF1A5C36), Color(0xFF2E7D52)])
              : null,
          color: onTap == null ? Colors.grey[300] : null,
          borderRadius: BorderRadius.circular(18),
          boxShadow: onTap != null
              ? [BoxShadow(color: const Color(0xFF1A5C36).withValues(alpha: 0.38), blurRadius: 18, offset: const Offset(0, 8))]
              : null,
        ),
        child: Center(child: loading
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(_errorMsg,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(width: size, height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color));
  }
}
