import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/market_models.dart';

class LiveChartWidget extends StatefulWidget {
  const LiveChartWidget({
    super.key,
    required this.candles,
    required this.style,
    this.height = 230,
    this.interactive = true,
  });

  final List<PriceCandle> candles;
  final ChartStyle style;
  final double height;
  final bool interactive;

  @override
  State<LiveChartWidget> createState() => _LiveChartWidgetState();
}

class _LiveChartWidgetState extends State<LiveChartWidget> {
  int? _selectedIndex;

  void _updateSelection(Offset localPos, double width) {
    if (!widget.interactive || widget.candles.isEmpty) return;
    final chartWidth = width - 54;
    if (chartWidth <= 0) return;
    final ratio = (localPos.dx / chartWidth).clamp(0.0, 1.0).toDouble();
    final idx = (ratio * (widget.candles.length - 1)).round();
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inspected = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.candles.length)
        ? widget.candles[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.interactive && inspected != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Время ${RickFormatters.timeHm(inspected.timestamp)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'O:${inspected.open.toStringAsFixed(3)}  '
                  'H:${inspected.high.toStringAsFixed(3)}  '
                  'L:${inspected.low.toStringAsFixed(3)}  '
                  'C:${inspected.close.toStringAsFixed(3)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: inspected.isBullish
                        ? RickColors.portalGreen
                        : RickColors.dangerRed,
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onHorizontalDragStart: widget.interactive
                    ? (d) =>
                        _updateSelection(d.localPosition, constraints.maxWidth)
                    : null,
                onHorizontalDragUpdate: widget.interactive
                    ? (d) =>
                        _updateSelection(d.localPosition, constraints.maxWidth)
                    : null,
                onHorizontalDragEnd: widget.interactive
                    ? (_) => setState(() => _selectedIndex = null)
                    : null,
                onTapDown: widget.interactive
                    ? (d) =>
                        _updateSelection(d.localPosition, constraints.maxWidth)
                    : null,
                onTapUp: widget.interactive
                    ? (_) => setState(() => _selectedIndex = null)
                    : null,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _LiveChartPainter(
                      candles: widget.candles,
                      style: widget.style,
                      selectedIndex: _selectedIndex,
                      gridColor: cs.outlineVariant.withValues(alpha: 0.3),
                      labelColor: cs.onSurfaceVariant,
                      isInteractive: widget.interactive,
                    ),
                    size: Size(constraints.maxWidth, widget.height),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LiveChartPainter extends CustomPainter {
  const _LiveChartPainter({
    required this.candles,
    required this.style,
    required this.selectedIndex,
    required this.gridColor,
    required this.labelColor,
    required this.isInteractive,
  });

  final List<PriceCandle> candles;
  final ChartStyle style;
  final int? selectedIndex;
  final Color gridColor;
  final Color labelColor;
  final bool isInteractive;

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    final rightPad = isInteractive ? 54.0 : 4.0;
    const double topPad = 10.0;
    const double bottomPad = 14.0;

    final chartWidth = size.width - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    double minP = candles.map((c) => c.low).reduce(min);
    double maxP = candles.map((c) => c.high).reduce(max);
    final pad = max((maxP - minP) * 0.12, 0.008);
    minP -= pad;
    maxP += pad;
    final range = max(maxP - minP, 0.0001);

    double yForPrice(double p) =>
        topPad + chartHeight - ((p - minP) / range) * chartHeight;

    // Horizontal grid & price labels
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const gridLines = 4;
    for (int i = 0; i <= gridLines; i++) {
      final t = i / gridLines;
      final y = topPad + chartHeight * t;
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);

      if (isInteractive) {
        final priceVal = maxP - (range * t);
        final tp = TextPainter(
          text: TextSpan(
            text: priceVal.toStringAsFixed(3),
            style: TextStyle(
              color: labelColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(chartWidth + 6, y - tp.height / 2));
      }
    }

    final stepX =
        candles.length > 1 ? chartWidth / (candles.length - 1) : chartWidth;

    if (style == ChartStyle.line) {
      final isUp = candles.last.close >= candles.first.open;
      final lineColor = isUp ? RickColors.portalGreen : RickColors.dangerRed;

      final linePath = Path();
      final fillPath = Path();

      for (int i = 0; i < candles.length; i++) {
        final x = i * stepX;
        final y = yForPrice(candles[i].close);
        if (i == 0) {
          linePath.moveTo(x, y);
          fillPath.moveTo(x, topPad + chartHeight);
          fillPath.lineTo(x, y);
        } else {
          linePath.lineTo(x, y);
          fillPath.lineTo(x, y);
        }
      }
      fillPath.lineTo((candles.length - 1) * stepX, topPad + chartHeight);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.30),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, topPad, chartWidth, chartHeight));
      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, strokePaint);
    } else {
      // Candlestick rendering
      final candleWidth = (chartWidth / candles.length * 0.62).clamp(3.0, 12.0).toDouble();

      for (int i = 0; i < candles.length; i++) {
        final c = candles[i];
        final x = (i + 0.5) * (chartWidth / candles.length);
        final color = c.isBullish ? RickColors.portalGreen : RickColors.dangerRed;

        final wickPaint = Paint()
          ..color = color.withValues(alpha: 0.85)
          ..strokeWidth = 1.4;
        canvas.drawLine(
          Offset(x, yForPrice(c.high)),
          Offset(x, yForPrice(c.low)),
          wickPaint,
        );

        final openY = yForPrice(c.open);
        final closeY = yForPrice(c.close);
        final topY = min(openY, closeY);
        final bodyHeight = max((closeY - openY).abs(), 2.2);

        final bodyRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - candleWidth / 2, topY, candleWidth, bodyHeight),
          const Radius.circular(2),
        );
        canvas.drawRRect(bodyRect, Paint()..color = color);
      }
    }

    // Current price dashed marker line
    final lastClose = candles.last.close;
    final lastY = yForPrice(lastClose);
    final markerColor =
        candles.last.isBullish ? RickColors.portalGreen : RickColors.dangerRed;
    final dashPaint = Paint()
      ..color = markerColor.withValues(alpha: 0.55)
      ..strokeWidth = 1.1;
    for (double dx = 0; dx < chartWidth; dx += 8) {
      canvas.drawLine(Offset(dx, lastY), Offset(min(dx + 4, chartWidth), lastY), dashPaint);
    }

    // Crosshair on user drag
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < candles.length) {
      final idx = selectedIndex!;
      final c = candles[idx];
      final x = style == ChartStyle.line
          ? idx * stepX
          : (idx + 0.5) * (chartWidth / candles.length);
      final y = yForPrice(c.close);

      final crossPaint = Paint()
        ..color = RickColors.rickCyan.withValues(alpha: 0.75)
        ..strokeWidth = 1.2;
      canvas.drawLine(Offset(x, topPad), Offset(x, topPad + chartHeight), crossPaint);
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), crossPaint);
      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = RickColors.rickCyan);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveChartPainter oldDelegate) => true;
}
