import 'package:shared_preferences/shared_preferences.dart';

class CurrencyService {
  static const _kUsdRate = 'fv_usd_rate';
  static const double defaultUsdRate = 87.50;

  Future<double> loadUsdRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_kUsdRate) ?? defaultUsdRate;
  }

  Future<void> saveUsdRate(double rate) async {
    if (rate <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kUsdRate, rate);
  }
}
