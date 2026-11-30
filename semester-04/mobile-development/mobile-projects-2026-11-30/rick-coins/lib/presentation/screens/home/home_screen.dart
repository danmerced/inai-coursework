import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/market_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/event_ticker_banner.dart';
import '../../widgets/live_chart_widget.dart';
import '../../widgets/portal_vortex.dart';
import '../topup/topup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  void _openTopUp(BuildContext context, {int initialTab = 0}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TopUpScreen(initialTab: initialTab),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.wallet, app.exchange, app.theme]),
      builder: (context, _) {
        final price = app.exchange.currentPrice;
        final totalUsd = app.wallet.portfolioValueUsd(price);
        final pnlUsd = app.wallet.unrealizedPnlUsd(price);
        final pnlPct = app.wallet.unrealizedPnlPercent(price);
        final isPnlUp = pnlUsd >= 0;
        final priceUp = app.exchange.changePercent >= 0;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const PortalVortex(size: 32, speedMultiplier: 1.4),
                const SizedBox(width: 10),
                const Text('RickCoins'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'C-137',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Переключить тему',
                icon: Icon(
                  app.theme.isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
                onPressed: app.theme.toggle,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // Portfolio Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: app.theme.isDark
                        ? [
                            const Color(0xFF102418),
                            const Color(0xFF0E1D27),
                          ]
                        : [
                            const Color(0xFFE7F9EC),
                            const Color(0xFFE4F4FA),
                          ],
                  ),
                  border: Border.all(
                    color: cs.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Общий баланс портфеля',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (isPnlUp
                                    ? RickColors.portalGreen
                                    : RickColors.dangerRed)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'PnL ${RickFormatters.percent(pnlPct)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: isPnlUp
                                  ? (app.theme.isDark
                                      ? RickColors.portalGreen
                                      : const Color(0xFF138A24))
                                  : RickColors.dangerRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      RickFormatters.usd(totalUsd),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _BalancePill(
                            label: 'RickCoins',
                            value: RickFormatters.rc(app.wallet.rcBalance),
                            subvalue: RickFormatters.usd(
                              app.wallet.rcValueUsd(price),
                            ),
                            accent: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _BalancePill(
                            label: 'Фиат USD',
                            value: RickFormatters.usd(app.wallet.usdBalance),
                            subvalue: 'Доступно для торгов',
                            accent: cs.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: _QuickActionBtn(
                      icon: Icons.add_circle_rounded,
                      label: 'Пополнить',
                      color: RickColors.portalGreen,
                      onTap: () => _openTopUp(context, initialTab: 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionBtn(
                      icon: Icons.bolt_rounded,
                      label: 'Майнить',
                      color: RickColors.mortyYellow,
                      onTap: () => _openTopUp(context, initialTab: 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionBtn(
                      icon: Icons.candlestick_chart_rounded,
                      label: 'Биржа',
                      color: RickColors.rickCyan,
                      onTap: () => onNavigateTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionBtn(
                      icon: Icons.picture_as_pdf_rounded,
                      label: 'Маркет',
                      color: RickColors.cosmicPurple,
                      onTap: () => onNavigateTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Active Multiverse Event Banner
              EventTickerBanner(
                event: app.exchange.activeEvent,
                secondsLeft: app.exchange.eventTicksRemaining,
                onShiftReality: app.exchange.triggerRandomMultiverseEvent,
              ),
              const SizedBox(height: 16),

              // Live Market Mini-Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onNavigateTab(1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'RC / USD',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: (priceUp
                                        ? RickColors.portalGreen
                                        : RickColors.dangerRed)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                RickFormatters.percent(
                                  app.exchange.changePercent,
                                ),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: priceUp
                                      ? RickColors.portalGreen
                                      : RickColors.dangerRed,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              RickFormatters.usd(price, decimals: 4),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LiveChartWidget(
                          candles: app.exchange.sparklineCandles,
                          style: ChartStyle.line,
                          height: 92,
                          interactive: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Recent Activities
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Последние активности',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${app.wallet.activities.length} опер.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...app.wallet.activities.take(8).map((act) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: act.type.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          act.type.icon,
                          color: act.type.color,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        act.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${act.subtitle} · ${RickFormatters.timeHm(act.timestamp)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      trailing: Text(
                        act.amountLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: act.isPositive
                              ? (app.theme.isDark
                                  ? RickColors.portalGreen
                                  : const Color(0xFF138A24))
                              : RickColors.dangerRed,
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

class _BalancePill extends StatelessWidget {
  const _BalancePill({
    required this.label,
    required this.value,
    required this.subvalue,
    required this.accent,
  });

  final String label;
  final String value;
  final String subvalue;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          Text(
            subvalue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  const _QuickActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
