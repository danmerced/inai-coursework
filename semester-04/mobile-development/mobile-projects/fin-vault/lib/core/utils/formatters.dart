class AppFormatters {
  AppFormatters._();

  static String money(
    double amount, {
    String currency = 'KGS',
    bool hidden = false,
    bool showSign = false,
  }) {
    if (hidden) return '•••••• $currency';
    final sign = showSign ? (amount >= 0 ? '+' : '-') : (amount < 0 ? '-' : '');
    final abs = amount.abs();
    final parts = abs.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );
    final decPart = parts[1] == '00' ? '' : '.${parts[1]}';
    return '$sign$intPart$decPart $currency';
  }

  static String compact(double value) {
    final abs = value.abs();
    if (abs >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }

  static String shortDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m.${dt.year}';
  }

  static String dateTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${shortDate(dt)} · $hh:$mm';
  }
}
