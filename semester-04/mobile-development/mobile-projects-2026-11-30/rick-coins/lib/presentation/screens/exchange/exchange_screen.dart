import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/market_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/event_ticker_banner.dart';
import '../../widgets/live_chart_widget.dart';

class ExchangeScreen extends StatefulWidget {
  const ExchangeScreen({super.key});

  @override
  State<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends State<ExchangeScreen> {
  OrderSide _side = OrderSide.buy;
  OrderType _type = OrderType.market;

  final _amountCtrl = TextEditingController(text: '25');
  final _limitPriceCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _limitPriceCtrl.dispose();
    super.dispose();
  }

  void _setPercentAmount(double fraction) {
    final app = AppScope.of(context);
    final price = app.exchange.currentPrice;
    double rcQty;
    if (_side == OrderSide.buy) {
      final maxRc = price > 0 ? (app.wallet.usdBalance / price) : 0.0;
      rcQty = maxRc * fraction;
    } else {
      rcQty = app.wallet.rcBalance * fraction;
    }
    _amountCtrl.text = rcQty.toStringAsFixed(2);
    setState(() {});
  }

  void _submitOrder() {
    final app = AppScope.of(context);
    final qty = double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
    final limitPrice = _type == OrderType.limit
        ? double.tryParse(_limitPriceCtrl.text.replaceAll(',', '.'))
        : null;

    final error = app.exchange.placeOrder(
      side: _side,
      type: _type,
      rcAmount: qty,
      limitPriceUsd: limitPrice,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error ??
                (_type == OrderType.market
                    ? '${_side == OrderSide.buy ? "Куплено" : "Продано"} ${RickFormatters.rc(qty)}'
                    : 'Лимитный ордер размещён в стакане'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.exchange, app.wallet]),
      builder: (context, _) {
        final ex = app.exchange;
        final price = ex.currentPrice;
        final isUp = ex.changePercent >= 0;

        if (_type == OrderType.limit && _limitPriceCtrl.text.isEmpty) {
          _limitPriceCtrl.text = price.toStringAsFixed(4);
        }

        final parsedQty =
            double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
        final calcPrice = _type == OrderType.limit
            ? (double.tryParse(_limitPriceCtrl.text.replaceAll(',', '.')) ??
                price)
            : price;
        final estUsd = parsedQty * calcPrice;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Биржа RC / USD'),
            actions: [
              SegmentedButton<ChartStyle>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                segments: const [
                  ButtonSegment(
                    value: ChartStyle.candles,
                    icon: Icon(Icons.candlestick_chart_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: ChartStyle.line,
                    icon: Icon(Icons.show_chart_rounded, size: 18),
                  ),
                ],
                selected: {ex.chartStyle},
                onSelectionChanged: (v) => ex.setChartStyle(v.first),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // Live Price Header & Stats
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    RickFormatters.usd(price, decimals: 4),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (isUp
                              ? RickColors.portalGreen
                              : RickColors.dangerRed)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      RickFormatters.percent(ex.changePercent),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: isUp
                            ? RickColors.portalGreen
                            : RickColors.dangerRed,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniStat('Макс', RickFormatters.usd(ex.highPeriod, decimals: 3)),
                  _MiniStat('Мин', RickFormatters.usd(ex.lowPeriod, decimals: 3)),
                  _MiniStat('Объём', '${RickFormatters.compact(ex.volumePeriod)} RC'),
                ],
              ),
              const SizedBox(height: 12),

              // Chart Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: ChartTimeframe.values.map((tf) {
                          final selected = ex.timeframe == tf;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(tf.label),
                              selected: selected,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) => ex.setTimeframe(tf),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      LiveChartWidget(
                        candles: ex.currentCandles,
                        style: ex.chartStyle,
                        height: 220,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Active Multiverse Event
              EventTickerBanner(
                event: ex.activeEvent,
                secondsLeft: ex.eventTicksRemaining,
                onShiftReality: ex.triggerRandomMultiverseEvent,
              ),
              const SizedBox(height: 14),

              // Order Placement Panel
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<OrderSide>(
                        segments: const [
                          ButtonSegment(
                            value: OrderSide.buy,
                            label: Text('Купить RC'),
                            icon: Icon(Icons.trending_up_rounded),
                          ),
                          ButtonSegment(
                            value: OrderSide.sell,
                            label: Text('Продать RC'),
                            icon: Icon(Icons.trending_down_rounded),
                          ),
                        ],
                        selected: {_side},
                        onSelectionChanged: (v) =>
                            setState(() => _side = v.first),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Рыночный'),
                            selected: _type == OrderType.market,
                            onSelected: (_) =>
                                setState(() => _type = OrderType.market),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Лимитный'),
                            selected: _type == OrderType.limit,
                            onSelected: (_) {
                              _limitPriceCtrl.text = price.toStringAsFixed(4);
                              setState(() => _type = OrderType.limit);
                            },
                          ),
                          const Spacer(),
                          Text(
                            _side == OrderSide.buy
                                ? 'Баланс: ${RickFormatters.usd(app.wallet.usdBalance)}'
                                : 'Баланс: ${RickFormatters.rc(app.wallet.rcBalance)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_type == OrderType.limit) ...[
                        TextField(
                          controller: _limitPriceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Целевая цена (USD за 1 RC)',
                            prefixIcon: Icon(Icons.price_change_outlined),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Количество RickCoins (RC)',
                          prefixIcon: Icon(Icons.toll_rounded),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (final pct in [0.25, 0.5, 0.75, 1.0])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    minimumSize: Size.zero,
                                  ),
                                  onPressed: () => _setPercentAmount(pct),
                                  child: Text(
                                    '${(pct * 100).round()}%',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Итого к ${_side == OrderSide.buy ? "списанию" : "получению"}:',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          Text(
                            RickFormatters.usd(estUsd),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _side == OrderSide.buy
                              ? RickColors.portalGreen
                              : RickColors.dangerRed,
                          foregroundColor: _side == OrderSide.buy
                              ? Colors.black
                              : Colors.white,
                        ),
                        onPressed: _submitOrder,
                        child: Text(
                          '${_side.label} (${_type.label})',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Orders History
              Text(
                'Ордера и история сделок (${ex.orders.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...ex.orders.map((order) {
                final isBuy = order.side == OrderSide.buy;
                final isPending = order.status == OrderStatus.pending;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (isBuy
                                ? RickColors.portalGreen
                                : RickColors.dangerRed)
                            .withValues(alpha: 0.16),
                        child: Icon(
                          isBuy
                              ? Icons.north_east_rounded
                              : Icons.south_west_rounded,
                          color: isBuy
                              ? RickColors.portalGreen
                              : RickColors.dangerRed,
                        ),
                      ),
                      title: Text(
                        '${order.side.label} · ${RickFormatters.rc(order.rcAmount)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${order.type.label} @ ${RickFormatters.usd(order.priceUsd, decimals: 4)} · ${order.status.label}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      trailing: isPending
                          ? TextButton(
                              onPressed: () => ex.cancelOrder(order.id),
                              child: const Text('Отмена'),
                            )
                          : Text(
                              RickFormatters.usd(order.totalUsd),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
