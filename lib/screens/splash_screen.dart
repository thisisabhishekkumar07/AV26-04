import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _grainController;

  late final Animation<double> _bgFade;
  late final Animation<double> _fieldRise;
  late final Animation<double> _farmerFade;
  late final Animation<double> _logoFade;
  late final Animation<double> _taglineFade;
  late final Animation<double> _cardSlide;
  late final Animation<double> _basketScale;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..forward();

    _grainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _bgFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    _fieldRise = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.10, 0.48, curve: Curves.easeOutCubic),
    );

    _farmerFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.30, 0.62, curve: Curves.easeOut),
    );

    _basketScale = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.38, 0.68, curve: Curves.elasticOut),
    );

    _cardSlide = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.56, 0.85, curve: Curves.easeOutCubic),
    );

    _logoFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.62, 0.90, curve: Curves.easeOut),
    );

    _taglineFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.72, 1.0, curve: Curves.easeOut),
    );

    Timer(const Duration(milliseconds: 3900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _grainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _grainController]),
        builder: (context, child) {
          return Stack(
            children: [
              _buildBackground(),
              _buildSunGlow(size),
              _buildField(size),
              _buildFloatingDust(size),
              _buildFarmersAndBasket(size),
              _buildGrainCollectionAnimation(size),
              _buildGlassTitleCard(size),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground() {
    return Opacity(
      opacity: _bgFade.value,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD8F1E2),
              Color(0xFFF8E7B8),
              Color(0xFFBFD7A6),
              Color(0xFF19402A),
            ],
            stops: [0.0, 0.32, 0.62, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildSunGlow(Size size) {
    return Positioned(
      top: size.height * 0.08,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: _bgFade.value,
        child: Center(
          child: Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFFD875).withOpacity(0.75),
                  const Color(0xFFFFB95A).withOpacity(0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(Size size) {
    return Positioned.fill(
      child: Transform.translate(
        offset: Offset(0, 80 * (1 - _fieldRise.value)),
        child: Opacity(
          opacity: _fieldRise.value,
          child: CustomPaint(
            painter: _PremiumFieldPainter(progress: _fieldRise.value),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingDust(Size size) {
    final dust = List.generate(16, (index) => index);

    return Stack(
      children: dust.map((i) {
        final random = Random(i);
        final left = random.nextDouble() * size.width;
        final baseTop = size.height * (0.18 + random.nextDouble() * 0.35);
        final movement = sin((_grainController.value * 2 * pi) + i) * 10;

        return Positioned(
          left: left,
          top: baseTop + movement,
          child: Opacity(
            opacity: 0.18 + random.nextDouble() * 0.22,
            child: Container(
              width: 5 + random.nextDouble() * 6,
              height: 5 + random.nextDouble() * 6,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD77A),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFC857).withOpacity(0.25),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFarmersAndBasket(Size size) {
    return Positioned(
      bottom: size.height * 0.18,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: _farmerFade.value,
        child: SizedBox(
          height: 210,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                left: size.width * 0.14,
                bottom: 12,
                child: Transform.scale(
                  scale: 0.92,
                  child: const _FarmerCharacter(
                    shirtColor: Color(0xFF2F6B3F),
                    pantColor: Color(0xFF5A3B24),
                    hatColor: Color(0xFFE3B95F),
                    isLeftFacing: false,
                  ),
                ),
              ),
              Positioned(
                right: size.width * 0.13,
                bottom: 12,
                child: Transform.scale(
                  scale: 0.88,
                  child: const _FarmerCharacter(
                    shirtColor: Color(0xFFBB8741),
                    pantColor: Color(0xFF354B35),
                    hatColor: Color(0xFFF0CC75),
                    isLeftFacing: true,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: ScaleTransition(
                  scale: _basketScale,
                  child: const _GrainBasket(),
                ),
              ),
              Positioned(
                left: size.width * 0.23,
                bottom: 16,
                child: const _GrainSack(),
              ),
              Positioned(
                right: size.width * 0.23,
                bottom: 14,
                child: const _GrainSack(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrainCollectionAnimation(Size size) {
    final grains = List.generate(24, (index) => index);

    return Stack(
      children: grains.map((i) {
        final random = Random(i + 90);

        final startFromLeft = i % 2 == 0;
        final startX = startFromLeft
            ? size.width * (0.20 + random.nextDouble() * 0.18)
            : size.width * (0.62 + random.nextDouble() * 0.18);

        final startY = size.height * (0.58 + random.nextDouble() * 0.11);

        final endX = size.width * 0.50 + random.nextDouble() * 18 - 9;
        final endY = size.height * 0.70 + random.nextDouble() * 22;

        final delay = random.nextDouble() * 0.6;
        final rawProgress = (_grainController.value + delay) % 1.0;
        final progress = Curves.easeInOut.transform(rawProgress);

        final x = startX + (endX - startX) * progress;
        final arc = sin(progress * pi) * 60;
        final y = startY + (endY - startY) * progress - arc;

        final opacity = rawProgress < 0.12
            ? rawProgress / 0.12
            : rawProgress > 0.90
                ? (1 - rawProgress) / 0.10
                : 1.0;

        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: progress * pi,
              child: Container(
                width: 8,
                height: 13,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C85B),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE8A72D).withOpacity(0.25),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGlassTitleCard(Size size) {
    return Positioned(
      left: 24,
      right: 24,
      top: size.height * 0.12,
      child: Transform.translate(
        offset: Offset(0, 35 * (1 - _cardSlide.value)),
        child: Opacity(
          opacity: _cardSlide.value,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 26,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.24),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.34),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF123C24).withOpacity(0.16),
                      blurRadius: 30,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _logoFade,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFD56D),
                              Color(0xFFE69B2D),
                              Color(0xFF2F7D42),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFC857).withOpacity(0.32),
                              blurRadius: 22,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.agriculture_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeTransition(
                      opacity: _logoFade,
                      child: const Text(
                        'AgriSense AI',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: Color(0xFF153B28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeTransition(
                      opacity: _taglineFade,
                      child: const Text(
                        'Connecting farmers, grains, and smarter harvest decisions',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.5,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF355C3F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumFieldPainter extends CustomPainter {
  final double progress;

  _PremiumFieldPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final skyHazePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.00),
          const Color(0xFFFFE4A3).withOpacity(0.12),
          const Color(0xFF315E35).withOpacity(0.12),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      skyHazePaint,
    );

    final fieldPath = Path()
      ..moveTo(0, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.50,
        size.width * 0.5,
        size.height * 0.54,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.59,
        size.width,
        size.height * 0.52,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fieldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF92B96C),
          Color(0xFF447A3F),
          Color(0xFF153D25),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.5, size.width, size.height * 0.5));

    canvas.drawPath(fieldPath, fieldPaint);

    final rowPaint = Paint()
      ..color = const Color(0xFFFFD97A).withOpacity(0.34)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 12; i++) {
      final startX = size.width * (i / 11);
      final path = Path()
        ..moveTo(size.width * 0.50, size.height * 0.55)
        ..quadraticBezierTo(
          startX,
          size.height * 0.74,
          startX - size.width * 0.18,
          size.height,
        );

      final metrics = path.computeMetrics();
      for (final metric in metrics) {
        final visiblePath = metric.extractPath(0, metric.length * progress);
        canvas.drawPath(visiblePath, rowPaint);
      }
    }

    final cropPaint = Paint()
      ..color = const Color(0xFFCFE88A).withOpacity(0.58)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 46; i++) {
      final x = size.width * (i / 45);
      final baseY = size.height * (0.67 + (i % 5) * 0.055);
      final cropHeight = 18 + (i % 4) * 5;

      canvas.drawLine(
        Offset(x, baseY),
        Offset(x + 7, baseY - cropHeight * progress),
        cropPaint,
      );

      canvas.drawLine(
        Offset(x + 2, baseY),
        Offset(x - 6, baseY - cropHeight * 0.75 * progress),
        cropPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PremiumFieldPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _FarmerCharacter extends StatelessWidget {
  final Color shirtColor;
  final Color pantColor;
  final Color hatColor;
  final bool isLeftFacing;

  const _FarmerCharacter({
    required this.shirtColor,
    required this.pantColor,
    required this.hatColor,
    required this.isLeftFacing,
  });

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(isLeftFacing ? -1.0 : 1.0, 1.0),
      child: SizedBox(
        width: 92,
        height: 150,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 10,
              child: Container(
                width: 78,
                height: 20,
                decoration: BoxDecoration(
                  color: hatColor,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                width: 44,
                height: 28,
                decoration: BoxDecoration(
                  color: hatColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(40),
                    bottom: Radius.circular(12),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 25,
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFB77A4E),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 56,
              child: Container(
                width: 48,
                height: 56,
                decoration: BoxDecoration(
                  color: shirtColor,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            Positioned(
              top: 62,
              left: 14,
              child: Transform.rotate(
                angle: -0.65,
                child: Container(
                  width: 14,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB77A4E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 62,
              right: 14,
              child: Transform.rotate(
                angle: 0.65,
                child: Container(
                  width: 14,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB77A4E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 108,
              left: 29,
              child: Container(
                width: 14,
                height: 40,
                decoration: BoxDecoration(
                  color: pantColor,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              top: 108,
              right: 29,
              child: Container(
                width: 14,
                height: 40,
                decoration: BoxDecoration(
                  color: pantColor,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrainBasket extends StatelessWidget {
  const _GrainBasket();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 142,
      height: 102,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 124,
              height: 68,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFC6843C),
                    Color(0xFF8A5428),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(34),
                  bottomRight: Radius.circular(34),
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 58,
            child: Container(
              width: 136,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFE7B15E),
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),
          Positioned(
            bottom: 52,
            child: SizedBox(
              width: 112,
              height: 28,
              child: Stack(
                children: List.generate(9, (index) {
                  return Positioned(
                    left: index * 12.0,
                    bottom: index.isEven ? 8 : 2,
                    child: Container(
                      width: 18,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6CD63),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Positioned(
            bottom: 18,
            child: Container(
              width: 102,
              height: 2,
              color: Colors.white.withOpacity(0.20),
            ),
          ),
          Positioned(
            bottom: 34,
            child: Container(
              width: 112,
              height: 2,
              color: Colors.white.withOpacity(0.16),
            ),
          ),
        ],
      ),
    );
  }
}

class _GrainSack extends StatelessWidget {
  const _GrainSack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 72,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 50,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFE8D0A0),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            child: Container(
              width: 38,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFFB99152),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Positioned(
            top: 30,
            child: Text(
              'GRAIN',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: Color(0xFF745021),
              ),
            ),
          ),
        ],
      ),
    );
  }
}