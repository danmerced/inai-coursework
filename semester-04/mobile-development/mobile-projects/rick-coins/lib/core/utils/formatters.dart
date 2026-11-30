class RickFormatters {
  RickFormatters._();

  static String rc(double amount, {int decimals = 2}) {
    final fixed = amount.toStringAsFixed(decimals);
    return '${_withSpaces(fixed)} RC';
  }

  static String usd(double amount, {int decimals = 2}) {
    final sign = amount < 0 ? '-' : '';
    final fixed = amount.abs().toStringAsFixed(decimals);
    return '$sign\$${_withSpaces(fixed)}';
  }

  static String percent(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  static String compact(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }

  static String timeHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String timeHms(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  static String _withSpaces(String numberStr) {
    final parts = numberStr.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buf.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(' ');
      }
    }
    if (parts.length > 1) {
      return '$buf.${parts[1]}';
    }
    return buf.toString();
  }
}
