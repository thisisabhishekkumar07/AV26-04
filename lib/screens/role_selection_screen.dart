import 'dart:ui';
import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedRole;
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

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
  void dispose() {
    _ctrl.dispose();
    super.dispose();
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
              height: 200,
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
                      const SizedBox(height: 40),
                      _RoleCard(
                        id: 'farmer',
                        selected: _selectedRole == 'farmer',
                        icon: Icons.agriculture_rounded,
                        iconBg: const LinearGradient(
                          colors: [Color(0xFF2E7D52), Color(0xFF1A5C36)],
                        ),
                        label: 'Farmer',
                        sublabel: 'किसान',
                        description:
                            'I want to sell crops, check prices, find subsidies, and connect with buyers.',
                        tags: const ['Sell Crops', 'Find Buyers', 'Subsidies', 'Market Prices'],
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
                      const SizedBox(height: 20),
                      _RoleCard(
                        id: 'vendor',
                        selected: _selectedRole == 'vendor',
                        icon: Icons.storefront_rounded,
                        iconBg: const LinearGradient(
                          colors: [Color(0xFFE87C2A), Color(0xFFD4610F)],
                        ),
                        label: 'Vendor / Buyer',
                        sublabel: 'व्यापारी / खरीदार',
                        description:
                            'I want to buy verified produce directly from farmers and micro-cooperatives.',
                        tags: const ['Buy Produce', 'Verified Farmers', 'Bulk Orders', 'Direct Trade'],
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
                      const SizedBox(height: 36),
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
    return GestureDetector(
      onTap: canContinue
          ? () {
              if (_selectedRole == 'farmer') {
                Navigator.of(context).pushNamed('/farmer-onboarding');
              } else {
                Navigator.of(context).pushNamed('/vendor-onboarding');
              }
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: canContinue
              ? LinearGradient(
                  colors: _selectedRole == 'farmer'
                      ? [const Color(0xFF1A5C36), const Color(0xFF2E7D52)]
                      : [const Color(0xFFE87C2A), const Color(0xFFD4610F)],
                )
              : null,
          color: canContinue ? null : const Color(0xFFDDE8E0),
          borderRadius: BorderRadius.circular(20),
          boxShadow: canContinue
              ? [
                  BoxShadow(
                    color: (_selectedRole == 'farmer'
                            ? const Color(0xFF1A5C36)
                            : const Color(0xFFE87C2A))
                        .withOpacity(0.35),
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
              canContinue ? 'Continue as ${_selectedRole == "farmer" ? "Farmer" : "Vendor"}' : 'Select a Role',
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
                height: 96,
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
                padding: const EdgeInsets.fromLTRB(22, 108, 22, 22),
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
                    const SizedBox(height: 14),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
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
          // Decorative circles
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
            top: 20,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white.withOpacity(0.22), size: 72),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tagBg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: tagColor,
        ),
      ),
    );
  }
}
