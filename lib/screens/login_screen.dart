import 'dart:math';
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
  final _otpCtrl   = TextEditingController();
  final _nameCtrl  = TextEditingController();

  // Step 0=phone, 1=otp, 2=name
  int _step = 0;
  bool _loading = false;
  bool _stayLoggedIn = false;
  String _errorMsg = '';
  late String _demoOtp;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  String _t(String k) => LanguageService.t(k);

  @override
  void initState() {
    super.initState();
    _demoOtp = _generateOtp();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _fadeIn  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _animCtrl.dispose(); _phoneCtrl.dispose(); _otpCtrl.dispose(); _nameCtrl.dispose();
    super.dispose();
  }

  String _generateOtp() {
    final rng = Random();
    return (100000 + rng.nextInt(900000)).toString();
  }

  void _sendOtp() async {
    if (_phoneCtrl.text.length < 10) {
      setState(() => _errorMsg = _t('invalid_phone')); return;
    }
    setState(() { _loading = true; _errorMsg = ''; });
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() { _loading = false; _step = 1; });
  }

  void _verifyOtp() async {
    if (!AuthService.verifyOtp(_otpCtrl.text.trim())) {
      setState(() => _errorMsg = _t('invalid_otp')); return;
    }
    setState(() { _loading = true; _errorMsg = ''; });
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() { _loading = false; _step = 2; }); // move to name step
  }

  void _submitName() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = _t('required')); return;
    }
    setState(() { _loading = true; _errorMsg = ''; });
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/role-selection', arguments: {
        'stayLoggedIn': _stayLoggedIn,
        'phone': _phoneCtrl.text.trim(),
        'name': _nameCtrl.text.trim(),
      });
    }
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
                        Text(_stepSubtitle(),
                            style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                        const SizedBox(height: 24),
                        _buildStepContent(),
                        if (_errorMsg.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildError(),
                        ],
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

  String _stepSubtitle() {
    if (_step == 0) return _t('enter_mobile_sub');
    if (_step == 1) return _t('enter_otp_sub');
    return _t('whats_name');
  }

  Widget _buildStepContent() {
    if (_step == 0) return _phoneStep();
    if (_step == 1) return _otpStep();
    return _nameStep();
  }

  Widget _phoneStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(_t('mobile_number')),
      const SizedBox(height: 8),
      _phoneField(),
      const SizedBox(height: 14),
      _stayLoggedInToggle(),
      const SizedBox(height: 20),
      _primaryBtn(
        label: _loading ? _t('sending_otp') : _t('send_otp'),
        onTap: _loading ? null : _sendOtp,
        loading: _loading,
      ),
      const SizedBox(height: 12),
      Center(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFF0FFF4), borderRadius: BorderRadius.circular(10)),
        child: Text('${_t('demo_otp')}: $_demoOtp',
            style: const TextStyle(fontSize: 12, color: Color(0xFF1A5C36), fontWeight: FontWeight.w600)),
      )),
    ]);
  }

  Widget _otpStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(_t('otp_code')),
      const SizedBox(height: 8),
      _otpField(),
      const SizedBox(height: 8),
      Align(alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => setState(() { _step = 0; _otpCtrl.clear(); _errorMsg = ''; _demoOtp = _generateOtp(); }),
            child: Text(_t('change_number'), style: const TextStyle(color: Color(0xFF1A5C36), fontWeight: FontWeight.w600)),
          )),
      const SizedBox(height: 8),
      _primaryBtn(
        label: _loading ? _t('verifying') : _t('verify_continue'),
        onTap: _loading ? null : _verifyOtp,
        loading: _loading,
      ),
      const SizedBox(height: 12),
      Center(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFF0FFF4), borderRadius: BorderRadius.circular(10)),
        child: Text('${_t('demo_otp')}: $_demoOtp',
            style: const TextStyle(fontSize: 12, color: Color(0xFF1A5C36), fontWeight: FontWeight.w600)),
      )),
    ]);
  }

  Widget _nameStep() {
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
      const SizedBox(height: 20),
      _primaryBtn(
        label: _loading ? _t('continue_btn') : _t('continue_btn'),
        onTap: _loading ? null : _submitName,
        loading: _loading,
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

  Widget _stayLoggedInToggle() {
    return GestureDetector(
      onTap: () => setState(() => _stayLoggedIn = !_stayLoggedIn),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _stayLoggedIn ? const Color(0xFFDCF0E4) : const Color(0xFFF3F7F4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _stayLoggedIn ? const Color(0xFF1A5C36) : const Color(0xFFD4E6DA),
            width: _stayLoggedIn ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22, height: 22,
            decoration: BoxDecoration(
              color: _stayLoggedIn ? const Color(0xFF1A5C36) : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _stayLoggedIn ? const Color(0xFF1A5C36) : const Color(0xFFB8C9BF), width: 2,
              ),
            ),
            child: _stayLoggedIn ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_t('stay_logged_in'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0E3320))),
            Text(_t('stay_sub'),
                style: TextStyle(fontSize: 12, color: Colors.grey[500])),
          ])),
        ]),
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

  Widget _otpField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F4), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4E6DA), width: 1.5),
      ),
      child: TextField(
        controller: _otpCtrl,
        keyboardType: TextInputType.number,
        maxLength: 6,
        autofocus: true,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 12, color: Color(0xFF0E3320)),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: '— — — — — —',
          hintStyle: TextStyle(color: Color(0xFFAABBB5), letterSpacing: 8, fontSize: 18),
          counterText: '',
          contentPadding: EdgeInsets.symmetric(vertical: 18),
        ),
      ),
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
