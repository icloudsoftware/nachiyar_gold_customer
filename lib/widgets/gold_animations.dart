import 'dart:math' as math;
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Sweeps a crisp, narrow diagonal specular light glint across gold cards and CTA buttons.
class GoldShimmerSweep extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final BorderRadius borderRadius;
  final double opacity;

  const GoldShimmerSweep({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 3000),
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.opacity = 0.34,
  });

  @override
  State<GoldShimmerSweep> createState() => _GoldShimmerSweepState();
}

class _GoldShimmerSweepState extends State<GoldShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  // Smooth glint during first 48% of cycle, calm pause for remaining 52%
                  final raw = _controller.value;
                  if (raw > 0.48) return const SizedBox.shrink();
                  final progress = Curves.easeInOutCubic.transform(raw / 0.48);
                  return CustomPaint(
                    painter: _GoldSheenPainter(
                      progress: progress,
                      opacity: widget.opacity,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldSheenPainter extends CustomPainter {
  final double progress;
  final double opacity;

  _GoldSheenPainter({required this.progress, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Narrow diagonal specular highlight beam (~22% of width)
    final beamWidth = (size.width * 0.24).clamp(28.0, 76.0);
    final slant = size.height * 0.45;
    final startX = -beamWidth - slant;
    final endX = size.width + beamWidth + slant;
    final centerX = startX + (endX - startX) * progress;

    // Softly fade intensity near entry/exit edges so it never pops in/out
    final edgeFade = math.sin(progress * math.pi).clamp(0.0, 1.0);
    final effectiveOpacity = opacity * (0.35 + 0.65 * edgeFade);

    final path = Path()
      ..moveTo(centerX - beamWidth * 0.5 + slant * 0.5, 0)
      ..lineTo(centerX + beamWidth * 0.5 + slant * 0.5, 0)
      ..lineTo(centerX + beamWidth * 0.5 - slant * 0.5, size.height)
      ..lineTo(centerX - beamWidth * 0.5 - slant * 0.5, size.height)
      ..close();

    final rect = Rect.fromLTWH(
      centerX - beamWidth * 0.6 - slant * 0.5,
      0,
      beamWidth * 1.2 + slant,
      size.height,
    );

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          NachiyarColors.goldCream.withValues(alpha: effectiveOpacity * 0.55),
          Colors.white.withValues(alpha: effectiveOpacity),
          NachiyarColors.goldCream.withValues(alpha: effectiveOpacity * 0.55),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.30, 0.50, 0.70, 1.0],
      ).createShader(rect);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GoldSheenPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}

/// Subtle drifting gold dust bokeh and twinkling 4-point gold stars for Royal Sapphire headers.
class FloatingGoldParticles extends StatefulWidget {
  final int count;
  final double maxOpacity;

  const FloatingGoldParticles({
    super.key,
    this.count = 16,
    this.maxOpacity = 0.65,
  });

  @override
  State<FloatingGoldParticles> createState() => _FloatingGoldParticlesState();
}

class _FloatingGoldParticlesState extends State<FloatingGoldParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_GoldSpec> _specs;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    final rng = math.Random(42);
    _specs = List.generate(widget.count, (i) {
      return _GoldSpec(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 2.2 + rng.nextDouble() * 4.2,
        speed: 0.4 + rng.nextDouble() * 0.8,
        phase: rng.nextDouble() * math.pi * 2,
        isStar: i % 3 == 0,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _GoldParticlesPainter(
              progress: _controller.value,
              specs: _specs,
              maxOpacity: widget.maxOpacity,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _GoldSpec {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double phase;
  final bool isStar;

  const _GoldSpec({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.isStar,
  });
}

class _GoldParticlesPainter extends CustomPainter {
  final double progress;
  final List<_GoldSpec> specs;
  final double maxOpacity;

  _GoldParticlesPainter({
    required this.progress,
    required this.specs,
    required this.maxOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress * math.pi * 2;

    for (final s in specs) {
      // Gentle upward drift wrapping smoothly
      final yNorm = (s.y - progress * s.speed * 0.35) % 1.0;
      final yPos = (yNorm < 0 ? yNorm + 1.0 : yNorm) * size.height;
      final xPos =
          s.x * size.width + math.sin(t * s.speed + s.phase) * 8.0;

      // Soft twinkle wave
      final twinkle = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 2 + s.phase));
      final alpha = (twinkle * maxOpacity).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = (s.isStar
                ? NachiyarColors.goldCream
                : NachiyarColors.goldVibrant)
            .withValues(alpha: alpha)
        ..style = PaintingStyle.fill;

      if (s.isStar) {
        _drawFourPointStar(canvas, Offset(xPos, yPos), s.size * 1.45, paint);
      } else {
        canvas.drawCircle(Offset(xPos, yPos), s.size * 0.55, paint);
      }
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + inner * 0.35,
        center.dy - inner * 0.35,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner * 0.35,
        center.dy + inner * 0.35,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.35,
        center.dy + inner * 0.35,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.35,
        center.dy - inner * 0.35,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GoldParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Soft breathing golden radial halo behind logos or profile avatars.
class GoldAuraPulse extends StatefulWidget {
  final Widget child;
  final double maxGlowRadius;
  final double glowOpacity;
  final EdgeInsetsGeometry padding;

  const GoldAuraPulse({
    super.key,
    required this.child,
    this.maxGlowRadius = 1.0,
    this.glowOpacity = 0.28,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  State<GoldAuraPulse> createState() => _GoldAuraPulseState();
}

class _GoldAuraPulseState extends State<GoldAuraPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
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
        final v = Curves.easeInOut.transform(_controller.value);
        final scale = 0.985 + (v * 0.03);
        final glow = widget.glowOpacity * (0.65 + v * 0.55);
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                radius: 0.52 + (v * 0.08 * widget.maxGlowRadius),
                colors: [
                  NachiyarColors.goldBright.withValues(alpha: glow),
                  NachiyarColors.gold.withValues(alpha: glow * 0.35),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Shimmering horizontal golden accent line with a traveling light spark.
class AnimatedGoldDivider extends StatefulWidget {
  final double height;
  final double widthFactor;

  const AnimatedGoldDivider({
    super.key,
    this.height = 1.4,
    this.widthFactor = 1.0,
  });

  @override
  State<AnimatedGoldDivider> createState() => _AnimatedGoldDividerState();
}

class _AnimatedGoldDividerState extends State<AnimatedGoldDivider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widget.widthFactor,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final p = Curves.easeInOut.transform(_controller.value);
          final s1 = (p - 0.18).clamp(0.0, 1.0);
          final s2 = p.clamp(0.0, 1.0);
          final s3 = (p + 0.18).clamp(0.0, 1.0);
          return Container(
            height: widget.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  NachiyarColors.gold.withValues(alpha: 0.45),
                  NachiyarColors.goldCream,
                  NachiyarColors.gold.withValues(alpha: 0.45),
                  Colors.transparent,
                ],
                stops: [0.0, s1, s2, s3, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Smooth staggered fade + slight upward slide entrance for cards and sections.
class GoldEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const GoldEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 18,
  });

  @override
  State<GoldEntrance> createState() => _GoldEntranceState();
}

class _GoldEntranceState extends State<GoldEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curve);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(curve);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Luxury branded screen loader replacing the heavy goldcoin Lottie:
/// Dual counter-rotating Royal Sapphire & Radiant Gold orbital arcs around a
/// breathing Nachiyar emblem with pulsing gold diamond dots underneath.
class NachiyarGoldLoader extends StatefulWidget {
  final double size;
  final String? label;

  const NachiyarGoldLoader({super.key, this.size = 96, this.label});

  @override
  State<NachiyarGoldLoader> createState() => _NachiyarGoldLoaderState();
}

class _NachiyarGoldLoaderState extends State<NachiyarGoldLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              final pulse = 0.94 + 0.08 * math.sin(t * math.pi * 2);
              return Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(widget.size),
                    painter: _GoldOrbitalLoaderPainter(progress: t),
                  ),
                  Transform.scale(
                    scale: pulse,
                    child: Container(
                      width: widget.size * 0.60,
                      height: widget.size * 0.60,
                      padding: EdgeInsets.all(widget.size * 0.07),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            NachiyarColors.navyDeep,
                            NachiyarColors.royalDeep,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: NachiyarColors.goldVibrant,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: NachiyarColors.gold.withValues(alpha: 0.35),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/NpLogo_transparent.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        const GoldButtonLoader(
          color: NachiyarColors.goldDeep,
          accentColor: NachiyarColors.royalMid,
          dotSize: 7,
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.label!,
            style: const TextStyle(
              color: NachiyarColors.royalDeep,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _GoldOrbitalLoaderPainter extends CustomPainter {
  final double progress;

  _GoldOrbitalLoaderPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerR = size.width * 0.47;
    final innerR = size.width * 0.38;

    // Subtle warm gold track
    final trackPaint = Paint()
      ..color = NachiyarColors.goldBorder.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawCircle(center, outerR, trackPaint);

    // Outer sweeping Zari Gold arc
    final outerAngle = progress * math.pi * 2;
    final outerRect = Rect.fromCircle(center: center, radius: outerR);
    final outerPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [
          Colors.transparent,
          NachiyarColors.gold,
          NachiyarColors.goldBright,
          Colors.white,
        ],
        stops: const [0.0, 0.55, 0.85, 1.0],
        transform: GradientRotation(outerAngle),
      ).createShader(outerRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      outerRect,
      outerAngle,
      math.pi * 1.15,
      false,
      outerPaint,
    );

    // Glowing gold orb at the leading tip of outer arc
    final tipAngle = outerAngle + math.pi * 1.15;
    final tipOffset = Offset(
      center.dx + outerR * math.cos(tipAngle),
      center.dy + outerR * math.sin(tipAngle),
    );
    canvas.drawCircle(
      tipOffset,
      4.0,
      Paint()..color = NachiyarColors.goldBright,
    );

    // Inner counter-rotating Royal Sapphire + Magenta shimmer arc
    final innerAngle = -progress * math.pi * 2;
    final innerRect = Rect.fromCircle(center: center, radius: innerR);
    final innerPaint = Paint()
      ..color = NachiyarColors.royalMid.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      innerRect,
      innerAngle,
      math.pi * 0.85,
      false,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldOrbitalLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Modern non-circular rhythmic diamond-wave loader for buttons (e.g. Login)
/// and sleek inline loading indicators.
class GoldButtonLoader extends StatefulWidget {
  final Color color;
  final Color? accentColor;
  final double dotSize;

  const GoldButtonLoader({
    super.key,
    this.color = NachiyarColors.ink,
    this.accentColor = NachiyarColors.royalDeep,
    this.dotSize = 7.5,
  });

  @override
  State<GoldButtonLoader> createState() => _GoldButtonLoaderState();
}

class _GoldButtonLoaderState extends State<GoldButtonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..repeat();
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
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final phase = (_controller.value - i * 0.16) % 1.0;
            final wave = math.sin(phase * math.pi * 2);
            final normalized = (wave + 1) * 0.5; // 0..1
            final scale = 0.65 + normalized * 0.55;
            final dy = -normalized * 4.5;
            final opacity = 0.40 + normalized * 0.60;
            final dotColor =
                (i.isOdd && widget.accentColor != null)
                    ? widget.accentColor!
                    : widget.color;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(
                  scale: scale,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: widget.dotSize,
                      height: widget.dotSize,
                      decoration: BoxDecoration(
                        color: dotColor.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

