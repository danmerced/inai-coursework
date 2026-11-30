import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class PortalVortex extends StatefulWidget {
  const PortalVortex({
    super.key,
    this.size = 110,
    this.child,
    this.speedMultiplier = 1.0,
    this.accentColor = RickColors.portalGreen,
  });

  final double size;
  final Widget? child;
  final double speedMultiplier;
  final Color accentColor;

  @override
  State<PortalVortex> createState() => _PortalVortexState();
}

class _PortalVortexState extends State<PortalVortex>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: (6000 / widget.speedMultiplier).round().clamp(1200, 12000).toInt(),
      ),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _PortalPainter(
                progress: _controller.value,
                accentColor: widget.accentColor,
              ),
              child: Center(child: child),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _PortalPainter extends CustomPainter {
  const _PortalPainter({
    required this.progress,
    required this.accentColor,
  });

  final double progress;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    final angleOffset = progress * 2 * pi;

    // Outer neon glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: 0.45),
          RickColors.portalLime.withValues(alpha: 0.2),
          Colors.transparent,
        ],
        stops: const [0.35, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, glowPaint);

    // Core swirling liquid disc
    final corePaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        transform: GradientRotation(angleOffset),
        colors: [
          const Color(0xFF0A2E08),
          accentColor,
          RickColors.portalLime,
          const Color(0xFF144B10),
          RickColors.rickCyan.withValues(alpha: 0.8),
          const Color(0xFF0A2E08),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.84));
    canvas.drawCircle(center, radius * 0.84, corePaint);

    // Spiral arms
    final spiralPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.5, radius * 0.045)
      ..strokeCap = StrokeCap.round;

    for (int arm = 0; arm < 3; arm++) {
      final path = Path();
      final baseAngle = angleOffset + (arm * 2 * pi / 3);
      for (int i = 0; i <= 22; i++) {
        final t = i / 22.0;
        final r = radius * 0.14 + (radius * 0.66 * t);
        final a = baseAngle + t * 2.7;
        final pt = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(path, spiralPaint);
    }

    // Orbiting energy bubbles
    final bubblePaint = Paint()..color = accentColor.withValues(alpha: 0.85);
    for (int i = 0; i < 6; i++) {
      final a = -angleOffset * 1.4 + i * (pi / 3);
      final r = radius * (0.76 + 0.08 * sin(angleOffset * 2 + i));
      final pt = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
      canvas.drawCircle(pt, max(2.0, radius * 0.045), bubblePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PortalPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}
