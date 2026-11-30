import 'package:flutter/material.dart';

enum ChartTimeframe {
  m1(label: '1M', volatilityScale: 1.0, stepMinutes: 1),
  m5(label: '5M', volatilityScale: 1.45, stepMinutes: 5),
  h1(label: '1H', volatilityScale: 2.1, stepMinutes: 60),
  d1(label: '1D', volatilityScale: 3.2, stepMinutes: 1440);

  const ChartTimeframe({
    required this.label,
    required this.volatilityScale,
    required this.stepMinutes,
  });

  final String label;
  final double volatilityScale;
  final int stepMinutes;
}

enum ChartStyle { line, candles }

enum OrderSide {
  buy(label: 'Купить RC'),
  sell(label: 'Продать RC');

  const OrderSide({required this.label});
  final String label;
}

enum OrderType {
  market(label: 'Рыночный'),
  limit(label: 'Лимитный');

  const OrderType({required this.label});
  final String label;
}

enum OrderStatus {
  filled(label: 'Исполнен'),
  pending(label: 'В ожидании'),
  cancelled(label: 'Отменён');

  const OrderStatus({required this.label});
  final String label;
}

class PriceCandle {
  const PriceCandle({
    required this.timestamp,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final DateTime timestamp;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  bool get isBullish => close >= open;
}

class TradeOrder {
  const TradeOrder({
    required this.id,
    required this.side,
    required this.type,
    required this.rcAmount,
    required this.priceUsd,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final OrderSide side;
  final OrderType type;
  final double rcAmount;
  final double priceUsd;
  final OrderStatus status;
  final DateTime createdAt;

  double get totalUsd => rcAmount * priceUsd;

  TradeOrder copyWith({
    OrderStatus? status,
    double? priceUsd,
  }) {
    return TradeOrder(
      id: id,
      side: side,
      type: type,
      rcAmount: rcAmount,
      priceUsd: priceUsd ?? this.priceUsd,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

class MultiverseEvent {
  const MultiverseEvent({
    required this.id,
    required this.dimension,
    required this.title,
    required this.description,
    required this.driftImpact,
    required this.volatilityBoost,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String dimension;
  final String title;
  final String description;

  /// Positive = bullish pump, negative = bearish dump.
  final double driftImpact;

  /// Multiplier applied to tick volatility while active.
  final double volatilityBoost;

  final IconData icon;
  final Color accentColor;

  bool get isBullish => driftImpact >= 0;
}
