import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import '../services/firebase_demo_initializer.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  String _t(String k) => LanguageService.t(k);
  String? _selectedRole;
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  // Passed from login screen
  bool _stayLoggedIn = false;
  String _phone = '';
  String _name = '';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 750))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _stayLoggedIn = args['stayLoggedIn'] as bool? ?? false;
      _phone = args['phone'] as String? ?? '';
      _name = args['name'] as String? ?? (args['name'] ?? '');
      // Handle Google Auth data
      final isGoogleAuth = args['isGoogleAuth'] as bool? ?? false;
      if (isGoogleAuth) {
        _phone = args['email'] as String? ?? _phone;
        _stayLoggedIn = true; // Auto-save Google auth
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (_selectedRole == null) return;

    // Save session (works for both phone OTP and Google auth)
    await AuthService.saveSession(role: _selectedRole!, phone: _phone, name: _name);

    // Initialize demo Firebase data for testing
    await FirebaseDemoInitializer.initializeDemoData();

    if (!mounted) return;
    switch (_selectedRole) {
      case 'farmer':
        Navigator.of(context).pushReplacementNamed('/farmer-onboarding');
        break;
      case 'logistics':
        Navigator.of(context).pushReplacementNamed('/logistics-onboarding');
        break;
      case 'vendor':
      default:
        Navigator.of(context).pushReplacementNamed('/vendor-onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF0F8F3),
                  Color(0xFFE8F5EC),
                  Color(0xFFFDF8EE),
                ],
              ),
            ),
          ),
          // Decorative top arc
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A5C36), Color(0x001A5C36)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(48)),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      _buildHeader(),
                      const SizedBox(height: 32),
                      // Farmer card
                      _RoleCard(
                        id: 'farmer',
                        selected: _selectedRole == 'farmer',
                        icon: Icons.agriculture_rounded,
                        iconBg: const LinearGradient(
                          colors: [Color(0xFF2E7D52), Color(0xFF1A5C36)],
                        ),
                        label: _t('farmer'),
                        sublabel: 'किसान',
                        description: _t('farmer_sub'),
                        tags: const ['Sell Crops', 'Find Buyers', 'Market Prices', 'Subsidies'],
                        tagColor: const Color(0xFF1A5C36),
                        tagBg: const Color(0xFFDCF0E4),
                        illustrationColors: const [
                          Color(0xFF92B96C),
                          Color(0xFF2E7D52),
                          Color(0xFFFFD875),
                        ],
                        accentColor: const Color(0xFF1A5C36),
                        onTap: () => setState(() => _selectedRole = 'farmer'),
                      ),
                      const SizedBox(height: 18),
                      // Logistics card
                      _RoleCard(
                        id: 'logistics',
                        selected: _selectedRole == 'logistics',
                        icon: Icons.local_shipping_rounded,
                        iconBg: const LinearGradient(
                          colors: [Color(0xFF1E6FA8), Color(0xFF2E88C5)],
                        ),
                        label: 'Logistics',
                        sublabel: 'परिवहन',
                        description:
                            'Offer transport vehicles, accept freight loads and earn from farmers.',
                        tags: const ['Offer Vehicles', 'Freight Loads', 'Earn Revenue', 'Find Farmers'],
                        tagColor: const Color(0xFF1E6FA8),
                        tagBg: const Color(0xFFD9EEF8),
                        illustrationColors: const [
                          Color(0xFF5BA8D4),
                          Color(0xFF1E6FA8),
                          Color(0xFFFFD875),
                        ],
                        accentColor: const Color(0xFF1E6FA8),
                        onTap: () => setState(() => _selectedRole = 'logistics'),
                      ),
                      const SizedBox(height: 18),
                      // Buyer / Vendor card
                      _RoleCard(
                        id: 'vendor',
                        selected: _selectedRole == 'vendor',
                        icon: Icons.storefront_rounded,
                        iconBg: const LinearGradient(
                          colors: [Color(0xFFE87C2A), Color(0xFFD4610F)],
                        ),
                        label: 'Buyer',
                        sublabel: 'खरीदार',
                        description:
                            'Buy verified produce directly from farmers and micro-cooperatives.',
                        tags: const ['Buy Produce', 'Direct Trade', 'Bulk Orders', 'Verified Farmers'],
                        tagColor: const Color(0xFFB25210),
                        tagBg: const Color(0xFFFBE9D8),
                        illustrationColors: const [
                          Color(0xFFE87C2A),
                          Color(0xFF4A7EC7),
                          Color(0xFFFFD875),
                        ],
                        accentColor: const Color(0xFFE87C2A),
                        onTap: () => setState(() => _selectedRole = 'vendor'),
                      ),
                      const SizedBox(height: 32),
                      _buildContinueButton(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Who are you?',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.95),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select your role to personalize your experience',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.78),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    final canContinue = _selectedRole != null;
    final accentColor = _selectedRole == 'farmer'
        ? const Color(0xFF1A5C36)
        : _selectedRole == 'logistics'
            ? const Color(0xFF1E6FA8)
            : const Color(0xFFE87C2A);
    final roleLabel = _selectedRole == 'farmer'
        ? 'Farmer'
        : _selectedRole == 'logistics'
            ? 'Logistics Provider'
            : 'Buyer';

    return GestureDetector(
      onTap: canContinue ? _handleContinue : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: canContinue
              ? LinearGradient(
                  colors: _selectedRole == 'farmer'
                      ? [const Color(0xFF1A5C36), const Color(0xFF2E7D52)]
                      : _selectedRole == 'logistics'
                          ? [const Color(0xFF1E6FA8), const Color(0xFF2E88C5)]
                          : [const Color(0xFFE87C2A), const Color(0xFFD4610F)],
                )
              : null,
          color: canContinue ? null : const Color(0xFFDDE8E0),
          borderRadius: BorderRadius.circular(20),
          boxShadow: canContinue
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              canContinue ? 'Continue as $roleLabel' : 'Select a Role',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: canContinue ? Colors.white : const Color(0xFFAABBAA),
                letterSpacing: 0.2,
              ),
            ),
            if (canContinue) ...[
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Role Card Widget ─────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final String id;
  final bool selected;
  final IconData icon;
  final LinearGradient iconBg;
  final String label;
  final String sublabel;
  final String description;
  final List<String> tags;
  final Color tagColor;
  final Color tagBg;
  final List<Color> illustrationColors;
  final Color accentColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.id,
    required this.selected,
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.sublabel,
    required this.description,
    required this.tags,
    required this.tagColor,
    required this.tagBg,
    required this.illustrationColors,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? accentColor : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? accentColor.withOpacity(0.22)
                  : Colors.black.withOpacity(0.07),
              blurRadius: selected ? 28 : 16,
              offset: const Offset(0, 8),
              spreadRadius: selected ? 2 : 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              // Top illustration strip
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 88,
                child: _buildIllustrationStrip(),
              ),
              // Selected check
              if (selected)
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 16),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 100, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: iconBg,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.30),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(icon, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1A2B22),
                              ),
                            ),
                            Text(
                              sublabel,
                              style: TextStyle(
                                fontSize: 14,
                                color: accentColor.withOpacity(0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tags.map((t) => _buildTag(t)).toList(),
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

  Widget _buildIllustrationStrip() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            illustrationColors[0].withOpacity(0.85),
            illustrationColors[1],
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            left: 30,
            top: 14,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: illustrationColors[2].withOpacity(0.3),
              ),
            ),
          ),
          Center(
            child: Icon(icon, color: Colors.white.withOpacity(0.22), size: 66),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: tagBg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tagColor,
        ),
      ),
    );
  }
}
