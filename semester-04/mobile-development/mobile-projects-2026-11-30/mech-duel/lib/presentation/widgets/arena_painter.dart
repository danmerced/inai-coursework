import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/game_entities.dart';
import '../../game/game_engine.dart';

class ArenaPainter extends CustomPainter {
  ArenaPainter({required this.engine}) : super(repaint: engine);

  final GameEngine engine;

  @override
  void paint(Canvas canvas, Size size) {
    _drawStars(canvas, size);
    _drawCenterDivider(canvas, size);
    _drawPowerUps(canvas, size);
    _drawProjectiles(canvas, size);
    _drawParticles(canvas, size);
    _drawFloatingTexts(canvas, size);
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final star in engine.stars) {
      paint.color = Colors.white.withValues(alpha: star.alpha);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  void _drawCenterDivider(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.5;
    final cx = size.width * 0.5;
    const dashHeight = 10.0;
    const dashSpace = 10.0;
    double startY = 20;
    while (startY < size.height - 20) {
      canvas.drawLine(
        Offset(cx, startY),
        Offset(cx, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  void _drawPowerUps(Canvas canvas, Size size) {
    for (final orb in engine.powerUps) {
      final center = Offset(orb.x * size.width, orb.y * size.height);
      final pulse = 1.0 + sin(orb.pulsePhase) * 0.14;
      final Color color;
      final String symbol;

      switch (orb.type) {
        case PowerUpType.heal:
          color = AppTheme.healGreen;
          symbol = '+';
          break;
        case PowerUpType.energyBoost:
          color = AppTheme.energyGold;
          symbol = '⚡';
          break;
        case PowerUpType.tripleShot:
          color = AppTheme.playerBlue;
          symbol = 'III';
          break;
      }

      // Outer glow
      canvas.drawCircle(
        center,
        22 * pulse,
        Paint()
          ..color = color.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      // Core circle
      canvas.drawCircle(
        center,
        15 * pulse,
        Paint()
          ..color = color.withValues(alpha: 0.9)
          ..style = PaintingStyle.fill,
      );

      // Symbol
      final tp = TextPainter(
        text: TextSpan(
          text: symbol,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _drawProjectiles(Canvas canvas, Size size) {
    for (final p in engine.projectiles) {
      final pos = Offset(p.x * size.width, p.y * size.height);
      final isUlt = p.type == ProjectileType.ultimate;
      final tailLen = isUlt ? 55.0 : 28.0;
      final dir = p.vx >= 0 ? -1.0 : 1.0;

      // Glowing trail
      final trailPaint = Paint()
        ..shader = LinearGradient(
          colors: [p.color, p.color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromPoints(pos, pos + Offset(dir * tailLen, 0)))
        ..strokeWidth = isUlt ? 14.0 : 6.0
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(pos, pos + Offset(dir * tailLen, 0), trailPaint);

      // Outer bloom
      canvas.drawCircle(
        pos,
        p.radius * 1.5,
        Paint()
          ..color = p.color.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Bright core
      canvas.drawCircle(pos, p.radius * 0.75, Paint()..color = Colors.white);
    }
  }

  void _drawParticles(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final pt in engine.particles) {
      paint.color = pt.color.withValues(alpha: pt.alpha);
      canvas.drawCircle(
        Offset(pt.x * size.width, pt.y * size.height),
        pt.size * pt.alpha,
        paint,
      );
    }
  }

  void _drawFloatingTexts(Canvas canvas, Size size) {
    for (final ft in engine.floatingTexts) {
      final tp = TextPainter(
        text: TextSpan(
          text: ft.text,
          style: TextStyle(
            color: ft.color.withValues(alpha: ft.alpha),
            fontSize: ft.fontSize,
            fontWeight: FontWeight.w900,
            shadows: const [
              Shadow(color: Colors.black, blurRadius: 6, offset: Offset(1, 1)),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pos = Offset(
        ft.x * size.width - tp.width / 2,
        ft.y * size.height - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) => false;
}
