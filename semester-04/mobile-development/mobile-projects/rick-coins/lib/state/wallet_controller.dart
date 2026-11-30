import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/utils/formatters.dart';
import '../data/rick_repository.dart';
import '../domain/models/wallet_models.dart';

class WalletController extends ChangeNotifier {
  WalletController(this._repository) {
    _seedActivities();
    _energyTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_microverseEnergy < maxEnergy) {
        _microverseEnergy = (_microverseEnergy + 1).clamp(0, maxEnergy).toInt();
        notifyListeners();
      }
    });
  }

  final RickRepository _repository;
  Timer? _energyTimer;

  static const int maxEnergy = 20;

  double _usdBalance = 420.00;
  double _rcBalance = 145.50;
  double _averageEntryPrice = 0.36;

  int _microverseEnergy = maxEnergy;
  int _totalMinedTaps = 0;
  double _totalMinedRc = 0.0;

  final List<WalletActivity> _activities = [];

  double get usdBalance => _usdBalance;
  double get rcBalance => _rcBalance;
  double get averageEntryPrice => _averageEntryPrice;
  int get microverseEnergy => _microverseEnergy;
  double get energyProgress => _microverseEnergy / maxEnergy;
  int get totalMinedTaps => _totalMinedTaps;
  double get totalMinedRc => _totalMinedRc;
  List<WalletActivity> get activities => List.unmodifiable(_activities);
  List<TopUpPack> get topUpPacks => List.unmodifiable(_repository.topUpPacks);

  void _seedActivities() {
    final now = DateTime.now();
    _activities.addAll([
      WalletActivity(
        id: 'act_1',
        type: ActivityType.topUp,
        title: 'Межпространственный перевод',
        subtitle: 'Стартовый депозит C-137',
        amountLabel: '+\$420.00',
        isPositive: true,
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      WalletActivity(
        id: 'act_2',
        type: ActivityType.tradeBuy,
        title: 'Покупка RickCoins',
        subtitle: 'По курсу \$0.3600',
        amountLabel: '+145.50 RC',
        isPositive: true,
        timestamp: now.subtract(const Duration(hours: 2, minutes: 10)),
      ),
    ]);
  }

  double portfolioValueUsd(double currentRcPrice) =>
      _usdBalance + (_rcBalance * currentRcPrice);

  double rcValueUsd(double currentRcPrice) => _rcBalance * currentRcPrice;

  double unrealizedPnlUsd(double currentRcPrice) =>
      (_rcBalance * currentRcPrice) - (_rcBalance * _averageEntryPrice);

  double unrealizedPnlPercent(double currentRcPrice) {
    if (_rcBalance <= 0 || _averageEntryPrice <= 0) return 0.0;
    return ((currentRcPrice - _averageEntryPrice) / _averageEntryPrice) * 100;
  }

  /// Deposit simulated fiat USD.
  void depositUsd(double amount, {String source = 'Портал-Карта •• 1370'}) {
    if (amount <= 0) return;
    _usdBalance += amount;
    _addActivity(
      type: ActivityType.topUp,
      title: 'Пополнение баланса USD',
      subtitle: source,
      amountLabel: '+${RickFormatters.usd(amount)}',
      isPositive: true,
    );
    notifyListeners();
  }

  /// Buy a predefined RickCoins pack directly.
  void buyTopUpPack(TopUpPack pack) {
    _rcBalance += pack.rcAmount;
    _addActivity(
      type: ActivityType.topUp,
      title: pack.title,
      subtitle: 'Оплачено ${RickFormatters.usd(pack.usdCost)}',
      amountLabel: '+${RickFormatters.rc(pack.rcAmount)}',
      isPositive: true,
    );
    notifyListeners();
  }

  /// Mini-game: tap Microverse Battery to mine small amounts of RC.
  double? tapMicroverseMiner() {
    if (_microverseEnergy <= 0) return null;
    _microverseEnergy -= 1;
    _totalMinedTaps += 1;

    final reward = (_totalMinedTaps % 5 == 0) ? 2.50 : 0.75;
    _rcBalance += reward;
    _totalMinedRc += reward;

    if (_totalMinedTaps % 5 == 0) {
      _addActivity(
        type: ActivityType.mine,
        title: 'Сброс заряда Микро-вселенной',
        subtitle: 'Бонус за серию из 5 импульсов',
        amountLabel: '+${RickFormatters.rc(reward)}',
        isPositive: true,
      );
    }
    notifyListeners();
    return reward;
  }

  /// Execute buy RC using USD balance.
  bool executeBuyRc({
    required double rcAmount,
    required double priceUsd,
    required String orderLabel,
  }) {
    final costUsd = rcAmount * priceUsd;
    if (rcAmount <= 0 || costUsd > _usdBalance + 0.0001) return false;

    final prevCost = _rcBalance * _averageEntryPrice;
    final newBalance = _rcBalance + rcAmount;
    _averageEntryPrice =
        newBalance > 0 ? (prevCost + costUsd) / newBalance : priceUsd;

    _usdBalance = (_usdBalance - costUsd).clamp(0.0, double.infinity).toDouble();
    _rcBalance = newBalance;

    _addActivity(
      type: ActivityType.tradeBuy,
      title: 'Покупка ${RickFormatters.rc(rcAmount)}',
      subtitle: '$orderLabel · ${RickFormatters.usd(priceUsd, decimals: 4)}',
      amountLabel: '+${RickFormatters.rc(rcAmount)}',
      isPositive: true,
    );
    notifyListeners();
    return true;
  }

  /// Execute sell RC to USD balance.
  bool executeSellRc({
    required double rcAmount,
    required double priceUsd,
    required String orderLabel,
  }) {
    if (rcAmount <= 0 || rcAmount > _rcBalance + 0.0001) return false;

    final receivedUsd = rcAmount * priceUsd;
    _rcBalance = (_rcBalance - rcAmount).clamp(0.0, double.infinity).toDouble();
    _usdBalance += receivedUsd;

    _addActivity(
      type: ActivityType.tradeSell,
      title: 'Продажа ${RickFormatters.rc(rcAmount)}',
      subtitle: '$orderLabel · ${RickFormatters.usd(priceUsd, decimals: 4)}',
      amountLabel: '+${RickFormatters.usd(receivedUsd)}',
      isPositive: true,
    );
    notifyListeners();
    return true;
  }

  /// Spend RC on Marketplace PDF.
  bool spendRc({
    required double amount,
    required String title,
    required String subtitle,
  }) {
    if (amount <= 0 || amount > _rcBalance + 0.0001) return false;
    _rcBalance = (_rcBalance - amount).clamp(0.0, double.infinity).toDouble();
    _addActivity(
      type: ActivityType.marketPurchase,
      title: title,
      subtitle: subtitle,
      amountLabel: '-${RickFormatters.rc(amount)}',
      isPositive: false,
    );
    notifyListeners();
    return true;
  }

  /// Earn RC from Marketplace sale or author bonus.
  void earnRc({
    required double amount,
    required String title,
    required String subtitle,
  }) {
    if (amount <= 0) return;
    _rcBalance += amount;
    _addActivity(
      type: ActivityType.marketSale,
      title: title,
      subtitle: subtitle,
      amountLabel: '+${RickFormatters.rc(amount)}',
      isPositive: true,
    );
    notifyListeners();
  }

  void _addActivity({
    required ActivityType type,
    required String title,
    required String subtitle,
    required String amountLabel,
    required bool isPositive,
  }) {
    _activities.insert(
      0,
      WalletActivity(
        id: 'act_${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        title: title,
        subtitle: subtitle,
        amountLabel: amountLabel,
        isPositive: isPositive,
        timestamp: DateTime.now(),
      ),
    );
    if (_activities.length > 40) {
      _activities.removeLast();
    }
  }

  @override
  void dispose() {
    _energyTimer?.cancel();
    super.dispose();
  }
}
