import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/app_scope.dart';
import '../../widgets/portal_vortex.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String? _lastMinePopup;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1).toInt(),
    );
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _tapMiner() {
    final wallet = AppScope.of(context).wallet;
    final reward = wallet.tapMicroverseMiner();
    if (reward == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Батарея остывает — энергия восстановится через пару секунд!'),
          ),
        );
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _lastMinePopup = '+${RickFormatters.rc(reward)}');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final wallet = app.wallet;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Пополнение и Майнинг'),
            bottom: TabBar(
              controller: _tabCtrl,
              tabs: const [
                Tab(icon: Icon(Icons.add_card_rounded), text: 'Пополнить'),
                Tab(icon: Icon(Icons.bolt_rounded), text: 'Микро-вселенная'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              // TAB 1: Top-Up Packs & Fiat Deposit
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Быстрое пополнение USD для биржи',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Текущий баланс: ${RickFormatters.usd(wallet.usdBalance)}',
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [50.0, 150.0, 500.0].map((amount) {
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: FilledButton.tonal(
                                    onPressed: () {
                                      wallet.depositUsd(amount);
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Зачислено +${RickFormatters.usd(amount)}',
                                            ),
                                          ),
                                        );
                                    },
                                    child: Text('+\$${amount.round()}'),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Пакеты RickCoins (мгновенно)',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...wallet.topUpPacks.map((pack) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: pack.isPopular
                                ? pack.accentColor
                                : cs.outlineVariant.withValues(alpha: 0.5),
                            width: pack.isPopular ? 1.8 : 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: pack.accentColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.toll_rounded,
                                  color: pack.accentColor,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            pack.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        if (pack.bonusPercent > 0) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: pack.accentColor
                                                  .withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '+${pack.bonusPercent}%',
                                              style: TextStyle(
                                                color: pack.accentColor,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      pack.subtitle,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      RickFormatters.rc(pack.rcAmount),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                        color: pack.accentColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(84, 42),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                                onPressed: () {
                                  wallet.buyTopUpPack(pack);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Получено +${RickFormatters.rc(pack.rcAmount)}!',
                                        ),
                                      ),
                                    );
                                },
                                child: Text(RickFormatters.usd(pack.usdCost)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),

              // TAB 2: Microverse Battery Miner
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Батарея Микро-вселенной',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Тапай по порталу, чтобы добывать бесплатные RickCoins. Каждый 5-й импульс даёт повышенный заряд!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: _tapMiner,
                      child: PortalVortex(
                        size: 210,
                        speedMultiplier: 1.6,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 46,
                              color: Colors.white,
                            ),
                            Text(
                              _lastMinePopup ?? 'ТАП!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Энергия портала',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${wallet.microverseEnergy} / ${WalletController.maxEnergy}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: RickColors.portalGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: wallet.energyProgress,
                                minHeight: 10,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      '${wallet.totalMinedTaps}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      'Импульсов',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      RickFormatters.rc(wallet.totalMinedRc),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18,
                                        color: RickColors.portalGreen,
                                      ),
                                    ),
                                    Text(
                                      'Добыто всего',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
