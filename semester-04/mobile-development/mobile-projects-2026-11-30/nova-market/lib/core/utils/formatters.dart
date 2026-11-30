class AppFormatters {
  AppFormatters._();

  /// Formats price like 12 490 ₽
  static String price(double value) {
    final int rounded = value.round();
    final String raw = rounded.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final int posFromRight = raw.length - i;
      buffer.write(raw[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buffer.write(' ');
      }
    }
    return '$buffer ₽';
  }

  /// Formats date like 29.11.2026, 14:30
  static String dateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d.$m.$y, $hh:$mm';
  }
}
