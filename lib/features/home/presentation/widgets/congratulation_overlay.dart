import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Full-screen congratulation overlay shown when all daily tasks are completed.
/// Matches the "Sanctuary Bloom" Stitch design.
class CongratulationOverlay extends StatefulWidget {
  final int completedCount;
  final int totalCount;
  final String userName;
  final VoidCallback onDismiss;

  const CongratulationOverlay({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.userName,
    required this.onDismiss,
  });

  @override
  State<CongratulationOverlay> createState() => _CongratulationOverlayState();
}

class _CongratulationOverlayState extends State<CongratulationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _pulseController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _pulseAnimation;
  late final List<_PetalData> _petals;

  @override
  void initState() {
    super.initState();

    // Entrance fade + scale
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.elasticOut),
    );

    // Glow pulse for medallion
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Generate petals
    final random = Random();
    _petals = List.generate(20, (_) => _PetalData(random));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // ─── Dark glassmorphism overlay ─────────────────
            Positioned.fill(
              child: GestureDetector(
                onTap: () {}, // Block taps through
                child: Container(
                  color: const Color(0xB30F172A), // rgba(15,23,42,0.7)
                ),
              ),
            ),

            // ─── Floating leaf petals ──────────────────────
            ..._petals.map((p) => _FloatingPetal(data: p)),

            // ─── Celebration content ───────────────────────
            Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Memory Medallion
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: child,
                          );
                        },
                        child: _buildMedallion(),
                      ),
                      const SizedBox(height: 32),

                      // Title
                      Text(
                        'Amazing job, ${widget.userName}!',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),

                      // Stats
                      Text(
                        '${widget.completedCount}/${widget.totalCount} Tasks Completed.\nYou\'ve earned this moment.',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xE6DCFCE7), // green-100 with 90% opacity
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 64),

                      // Done button
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: widget.onDismiss,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D7A4F), // solid soft forest green
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              'Done',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedallion() {
    return Container(
      width: 192,
      height: 192,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0x804ADE80), // green-400/50
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x664ADE80),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: ClipOval(
        child: Image.asset(
          'assets/images/congratulation_forest.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// ─── Petal data model ─────────────────────────────────────────

class _PetalData {
  final double left; // 0..1 fraction of screen width
  final double size;
  final double duration; // seconds
  final double delay; // seconds

  _PetalData(Random r)
      : left = r.nextDouble(),
        size = r.nextDouble() * 15 + 10,
        duration = r.nextDouble() * 3 + 4,
        delay = r.nextDouble() * 5;
}

// ─── Floating petal widget ────────────────────────────────────

class _FloatingPetal extends StatefulWidget {
  final _PetalData data;

  const _FloatingPetal({required this.data});

  @override
  State<_FloatingPetal> createState() => _FloatingPetalState();
}

class _FloatingPetalState extends State<_FloatingPetal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _positionAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (widget.data.duration * 1000).toInt()),
      vsync: this,
    );

    _positionAnimation = Tween<double>(begin: 1.1, end: -0.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.8), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 0.8), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 0.0), weight: 30),
    ]).animate(_controller);
    _rotationAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );

    // Start after delay
    Future.delayed(Duration(milliseconds: (widget.data.delay * 1000).toInt()), () {
      if (mounted) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;
        return Positioned(
          left: widget.data.left * screenWidth,
          top: _positionAnimation.value * screenHeight,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: CustomPaint(
        size: Size(widget.data.size, widget.data.size),
        painter: _LeafPainter(),
      ),
    );
  }
}

// ─── Leaf shape painter ───────────────────────────────────────

class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x6686EFAC) // rgba(134,239,172,0.4)
      ..style = PaintingStyle.fill;

    final path = Path();
    // Leaf shape: roughly a pointed oval
    path.moveTo(size.width * 0.5, 0);
    path.quadraticBezierTo(size.width, size.height * 0.3, size.width * 0.5, size.height);
    path.quadraticBezierTo(0, size.height * 0.3, size.width * 0.5, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
