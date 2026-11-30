import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/models/music_models.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.pattern,
    this.size = 56,
    this.borderRadius = 14,
    this.icon,
    this.isPlaying = false,
  });

  final Color accentColor;
  final Color secondaryColor;
  final CoverPattern pattern;
  final double size;
  final double borderRadius;
  final IconData? icon;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [accentColor, secondaryColor],
                ),
              ),
            ),
            CustomPaint(
              painter: _CoverPatternPainter(
                pattern: pattern,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            Center(
              child: Icon(
                icon ?? _defaultIcon(pattern),
                size: size * 0.38,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            if (isPlaying)
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _defaultIcon(CoverPattern p) {
    switch (p) {
      case CoverPattern.vinyl:
        return Icons.album_rounded;
      case CoverPattern.waves:
        return Icons.waves_rounded;
      case CoverPattern.prism:
        return Icons.change_history_rounded;
      case CoverPattern.aurora:
        return Icons.auto_awesome_rounded;
      case CoverPattern.grid:
        return Icons.grid_4x4_rounded;
    }
  }
}

class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter({
    required this.pattern,
    required this.color,
  });

  final CoverPattern pattern;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final center = Offset(size.width / 2, size.height / 2);

    switch (pattern) {
      case CoverPattern.vinyl:
        for (double r = size.width * 0.18; r < size.width * 0.6; r += size.width * 0.11) {
          canvas.drawCircle(center, r, paint);
        }
        break;
      case CoverPattern.waves:
        for (int i = 1; i <= 4; i++) {
          final path = Path();
          final yBase = size.height * (i / 5);
          path.moveTo(0, yBase);
          for (double x = 0; x <= size.width; x += 6) {
            final y = yBase + sin((x / size.width) * pi * 2 + i) * (size.height * 0.06);
            path.lineTo(x, y);
          }
          canvas.drawPath(path, paint);
        }
        break;
      case CoverPattern.prism:
        final path = Path()
          ..moveTo(size.width * 0.5, size.height * 0.12)
          ..lineTo(size.width * 0.88, size.height * 0.84)
          ..lineTo(size.width * 0.12, size.height * 0.84)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case CoverPattern.aurora:
        final fill = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.25), size.width * 0.28, fill);
        canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.8), size.width * 0.24, fill);
        break;
      case CoverPattern.grid:
        final step = size.width / 4;
        for (double p = step; p < size.width; p += step) {
          canvas.drawLine(Offset(p, 0), Offset(p, size.height), paint);
          canvas.drawLine(Offset(0, p), Offset(size.width, p), paint);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) =>
      oldDelegate.pattern != pattern || oldDelegate.color != color;
}
