import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/rick_repository.dart';
import '../domain/models/market_models.dart';
import 'wallet_controller.dart';

class ExchangeController extends ChangeNotifier {
  ExchangeController(this._repository, this._wallet) {
    _initCandles();
    _activeEvent = _repository.events.first;
    _startTicker();
  }

  final RickRepository _repository;
  final WalletController _wallet;
  final Random _rng = Random();

  Timer? _tickTimer;
  int _tickCounter = 0;

  ChartTimeframe _timeframe = ChartTimeframe.m1;
  ChartStyle _chartStyle = ChartStyle.candles;

  final Map<ChartTimeframe, List<PriceCandle>> _candlesByTf = {};
  final List<TradeOrder> _orders = [];

  late MultiverseEvent _activeEvent;
  int _eventTicksRemaining = 24;
  String? _lastAutoFillMessage;

  ChartTimeframe get timeframe => _timeframe;
  ChartStyle get chartStyle => _chartStyle;
  MultiverseEvent get activeEvent => _activeEvent;
  int get eventTicksRemaining => _eventTicksRemaining;
  String? get lastAutoFillMessage => _lastAutoFillMessage;

  List<PriceCandle> get currentCandles =>
      List.unmodifiable(_candlesByTf[_timeframe] ?? const []);

  List<PriceCandle> get sparklineCandles =>
      List.unmodifiable(_candlesByTf[ChartTimeframe.m1] ?? const []);

  List<TradeOrder> get orders => List.unmodifiable(_orders);

  List<TradeOrder> get pendingOrders =>
      _orders.where((o) => o.status == OrderStatus.pending).toList();

  double get currentPrice {
    final list = _candlesByTf[ChartTimeframe.m1];
    if (list == null || list.isEmpty) return 0.42;
    return list.last.close;
  }

  double get openPrice24h {
    final list = _candlesByTf[_timeframe];
    if (list == null || list.isEmpty) return 0.40;
    return list.first.open;
  }

  double get changePercent {
    final open = openPrice24h;
    if (open <= 0) return 0.0;
    return ((currentPrice - open) / open) * 100;
  }

  double get highPeriod {
    final list = _candlesByTf[_timeframe];
    if (list == null || list.isEmpty) return currentPrice;
    return list.map((c) => c.high).reduce(max);
  }

  double get lowPeriod {
    final list = _candlesByTf[_timeframe];
    if (list == null || list.isEmpty) return currentPrice;
    return list.map((c) => c.low).reduce(min);
  }

  double get volumePeriod {
    final list = _candlesByTf[_timeframe];
    if (list == null || list.isEmpty) return 0.0;
    return list.fold<double>(0.0, (sum, c) => sum + c.volume);
  }

  void clearAutoFillMessage() {
    _lastAutoFillMessage = null;
  }

  void setTimeframe(ChartTimeframe tf) {
    if (_timeframe == tf) return;
    _timeframe = tf;
    notifyListeners();
  }

  void setChartStyle(ChartStyle style) {
    if (_chartStyle == style) return;
    _chartStyle = style;
    notifyListeners();
  }

  void triggerRandomMultiverseEvent() {
    final pool =
        _repository.events.where((e) => e.id != _activeEvent.id).toList();
    if (pool.isEmpty) return;
    _activeEvent = pool[_rng.nextInt(pool.length)];
    _eventTicksRemaining = 26 + _rng.nextInt(14);

    // Immediate shock jump on reality shift
    final jump = _activeEvent.driftImpact * (2.2 + _rng.nextDouble() * 1.8);
    _applyPriceTick(extraShock: jump);
    notifyListeners();
  }

  void _initCandles() {
    const double baseMean = 0.42;
    final now = DateTime.now();

    for (final tf in ChartTimeframe.values) {
      final list = <PriceCandle>[];
      double price = baseMean * (0.90 + _rng.nextDouble() * 0.2);

      for (int i = 39; i >= 0; i--) {
        final ts = now.subtract(Duration(minutes: i * tf.stepMinutes));
        final open = price;
        final drift = (baseMean - open) * 0.06;
        final noise = (_rng.nextDouble() - 0.49) * 0.028 * tf.volatilityScale;
        final close = (open + drift + noise).clamp(0.14, 1.85).toDouble();
        final wickUp = _rng.nextDouble() * 0.014 * tf.volatilityScale;
        final wickDown = _rng.nextDouble() * 0.014 * tf.volatilityScale;
        final high = max(open, close) + wickUp;
        final low = max(0.08, min(open, close) - wickDown);
        final volume = (800 + _rng.nextDouble() * 4500) * tf.volatilityScale;

        list.add(
          PriceCandle(
            timestamp: ts,
            open: open,
            high: high,
            low: low,
            close: close,
            volume: volume,
          ),
        );
        price = close;
      }
      _candlesByTf[tf] = list;
    }

    // Align latest close across timeframes
    final anchor = _candlesByTf[ChartTimeframe.m1]!.last.close;
    for (final tf in ChartTimeframe.values) {
      final list = _candlesByTf[tf]!;
      final last = list.last;
      list[list.length - 1] = PriceCandle(
        timestamp: last.timestamp,
        open: last.open,
        high: max(last.high, anchor),
        low: min(last.low, anchor),
        close: anchor,
        volume: last.volume,
      );
    }

    // Seed 2 initial orders in history
    _orders.addAll([
      TradeOrder(
        id: 'ORD-1371',
        side: OrderSide.buy,
        type: OrderType.market,
        rcAmount: 145.5,
        priceUsd: 0.3600,
        status: OrderStatus.filled,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 10)),
      ),
    ]);
  }

  void _startTicker() {
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickCounter++;
      _eventTicksRemaining--;
      if (_eventTicksRemaining <= 0) {
        triggerRandomMultiverseEvent();
        return;
      }
      _applyPriceTick();
      notifyListeners();
    });
  }

  void _applyPriceTick({double extraShock = 0.0}) {
    const double equilibrium = 0.44;
    final prev = currentPrice;

    // Mean-reverting stochastic step + active Multiverse Event drift
    final meanReversion = (equilibrium - prev) * 0.018;
    final eventDrift = _activeEvent.driftImpact * 0.35;
    final randomWalk =
        (_rng.nextDouble() - 0.5) * 0.014 * _activeEvent.volatilityBoost;

    final nextPrice =
        (prev * (1 + meanReversion + eventDrift + randomWalk + extraShock))
            .clamp(0.12, 2.50).toDouble();

    final now = DateTime.now();

    for (final tf in ChartTimeframe.values) {
      final list = _candlesByTf[tf]!;
      final last = list.last;
      final rollEveryTicks = switch (tf) {
        ChartTimeframe.m1 => 4,
        ChartTimeframe.m5 => 10,
        ChartTimeframe.h1 => 18,
        ChartTimeframe.d1 => 28,
      };

      if (_tickCounter % rollEveryTicks == 0) {
        list.add(
          PriceCandle(
            timestamp: now,
            open: last.close,
            high: max(last.close, nextPrice),
            low: min(last.close, nextPrice),
            close: nextPrice,
            volume: 350 + _rng.nextDouble() * 1400 * tf.volatilityScale,
          ),
        );
        if (list.length > 44) {
          list.removeAt(0);
        }
      } else {
        list[list.length - 1] = PriceCandle(
          timestamp: last.timestamp,
          open: last.open,
          high: max(last.high, nextPrice),
          low: min(last.low, nextPrice),
          close: nextPrice,
          volume: last.volume + (120 + _rng.nextDouble() * 350),
        );
      }
    }

    _processPendingLimitOrders(nextPrice);
  }

  void _processPendingLimitOrders(double price) {
    for (int i = 0; i < _orders.length; i++) {
      final order = _orders[i];
      if (order.status != OrderStatus.pending) continue;

      final shouldFillBuy =
          order.side == OrderSide.buy && price <= order.priceUsd;
      final shouldFillSell =
          order.side == OrderSide.sell && price >= order.priceUsd;

      if (shouldFillBuy) {
        final ok = _wallet.executeBuyRc(
          rcAmount: order.rcAmount,
          priceUsd: price,
          orderLabel: 'Лимит #${order.id}',
        );
        _orders[i] = order.copyWith(
          status: ok ? OrderStatus.filled : OrderStatus.cancelled,
          priceUsd: price,
        );
        if (ok) {
          _lastAutoFillMessage =
              'Лимитный ордер на покупку ${order.rcAmount.toStringAsFixed(1)} RC исполнен!';
        }
      } else if (shouldFillSell) {
        final ok = _wallet.executeSellRc(
          rcAmount: order.rcAmount,
          priceUsd: price,
          orderLabel: 'Лимит #${order.id}',
        );
        _orders[i] = order.copyWith(
          status: ok ? OrderStatus.filled : OrderStatus.cancelled,
          priceUsd: price,
        );
        if (ok) {
          _lastAutoFillMessage =
              'Лимитный ордер на продажу ${order.rcAmount.toStringAsFixed(1)} RC исполнен!';
        }
      }
    }
  }

  /// Returns null on success or an error message.
  String? placeOrder({
    required OrderSide side,
    required OrderType type,
    required double rcAmount,
    double? limitPriceUsd,
  }) {
    if (rcAmount <= 0) return 'Укажите количество RickCoins больше 0';

    final execPrice =
        type == OrderType.market ? currentPrice : (limitPriceUsd ?? currentPrice);
    if (execPrice <= 0) return 'Укажите корректную цену ордера';

    final orderId = 'ORD-${1372 + _orders.length}';

    if (type == OrderType.market) {
      final ok = side == OrderSide.buy
          ? _wallet.executeBuyRc(
              rcAmount: rcAmount,
              priceUsd: execPrice,
              orderLabel: 'Рынок #$orderId',
            )
          : _wallet.executeSellRc(
              rcAmount: rcAmount,
              priceUsd: execPrice,
              orderLabel: 'Рынок #$orderId',
            );

      if (!ok) {
        return side == OrderSide.buy
            ? 'Недостаточно USD на балансе. Пополните счёт!'
            : 'Недостаточно RickCoins на балансе.';
      }

      _orders.insert(
        0,
        TradeOrder(
          id: orderId,
          side: side,
          type: type,
          rcAmount: rcAmount,
          priceUsd: execPrice,
          status: OrderStatus.filled,
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return null;
    } else {
      // Basic pre-check for limit order
      if (side == OrderSide.buy && rcAmount * execPrice > _wallet.usdBalance) {
        return 'Недостаточно USD для обеспечения лимитного ордера.';
      }
      if (side == OrderSide.sell && rcAmount > _wallet.rcBalance) {
        return 'Недостаточно RickCoins для лимитного ордера.';
      }

      _orders.insert(
        0,
        TradeOrder(
          id: orderId,
          side: side,
          type: type,
          rcAmount: rcAmount,
          priceUsd: execPrice,
          status: OrderStatus.pending,
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return null;
    }
  }

  void cancelOrder(String orderId) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    if (_orders[idx].status != OrderStatus.pending) return;
    _orders[idx] = _orders[idx].copyWith(status: OrderStatus.cancelled);
    notifyListeners();
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }
}
