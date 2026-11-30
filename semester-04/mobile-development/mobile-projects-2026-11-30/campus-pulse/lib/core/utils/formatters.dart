class AppFormatters {
  AppFormatters._();

  static String timeOnly(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String chatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inDays == 0 && now.day == dt.day) {
      return timeOnly(dt);
    }
    if (diff.inDays <= 1 && now.day - dt.day == 1) {
      return 'Вчера';
    }
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m';
  }

  static String deadlineCountdown(DateTime due) {
    final now = DateTime.now();
    final diff = due.difference(now);

    if (diff.isNegative) return 'Просрочено';
    if (diff.inHours < 24) {
      if (diff.inHours == 0) return 'Через ${diff.inMinutes} мин';
      return 'Через ${diff.inHours} ч';
    }
    final days = diff.inDays;
    if (days == 1) return 'Завтра';
    if (days < 5) return 'Через $days дня';
    return 'Через $days дней';
  }
}
