import 'dart:typed_data';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Displays the customer's uploaded profile photo when available,
/// or a modern, gender-neutral Royal Sapphire & Zari Gold avatar otherwise.
class CustomerAvatar extends StatelessWidget {
  final Uint8List? photoBytes;
  final double size;

  const CustomerAvatar({
    super.key,
    required this.photoBytes,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (photoBytes != null && photoBytes!.isNotEmpty) {
      return ClipOval(
        child: Image.memory(
          photoBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: CustomPaint(
          size: Size.square(size),
          painter: _ModernNeutralAvatarPainter(),
        ),
      ),
    );
  }
}

class _ModernNeutralAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w / 2;
    final rect = Offset.zero & size;

    // 1. Rich modern sapphire-to-navy radial backdrop
    final bgPaint =
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.35, -0.45),
            radius: 1.15,
            colors: [
              Color(0xFF2B6BF3),
              NachiyarColors.royalMid,
              NachiyarColors.royalDeep,
              NachiyarColors.navyDeep,
            ],
            stops: [0.0, 0.35, 0.72, 1.0],
          ).createShader(rect);
    canvas.drawCircle(center, radius, bgPaint);

    // 2. Soft golden ambient glow behind the silhouette
    final glowPaint =
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.05),
            radius: 0.65,
            colors: [
              NachiyarColors.goldBright.withValues(alpha: 0.24),
              NachiyarColors.gold.withValues(alpha: 0.06),
              Colors.transparent,
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect);
    canvas.drawCircle(center, radius, glowPaint);

    // 3. Subtle decorative modern geometric ring
    final innerRingPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018
          ..color = NachiyarColors.goldCard.withValues(alpha: 0.22);
    canvas.drawCircle(center, radius * 0.86, innerRingPaint);

    // 4. Gender-neutral minimalist silhouette in Zari Gold gradient
    final goldShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFFF6D6),
        NachiyarColors.goldBright,
        NachiyarColors.goldVibrant,
        NachiyarColors.gold,
      ],
      stops: [0.0, 0.32, 0.72, 1.0],
    ).createShader(rect);

    final silhouettePaint = Paint()..shader = goldShader;

    // Head (clean modern circle)
    final headRadius = w * 0.175;
    final headCenter = Offset(w * 0.5, h * 0.365);
    canvas.drawCircle(headCenter, headRadius, silhouettePaint);

    // Shoulders (smooth, symmetric modern dome curve)
    final shoulderPath =
        Path()
          ..moveTo(w * 0.17, h * 0.94)
          ..cubicTo(
            w * 0.18,
            h * 0.63,
            w * 0.32,
            h * 0.59,
            w * 0.50,
            h * 0.59,
          )
          ..cubicTo(
            w * 0.68,
            h * 0.59,
            w * 0.82,
            h * 0.63,
            w * 0.83,
            h * 0.94,
          )
          ..close();
    canvas.drawPath(shoulderPath, silhouettePaint);

    // 5. Crisp top-left glass sheen for a modern 3D finish
    final sheenPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.22),
              Colors.white.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.55],
          ).createShader(rect);
    canvas.drawCircle(Offset(w * 0.30, h * 0.22), radius * 0.58, sheenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

