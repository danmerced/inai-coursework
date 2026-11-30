class MusicFormatters {
  MusicFormatters._();

  static String duration(Duration d) {
    final totalSeconds = d.inSeconds.clamp(0, 35999);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  static String totalDuration(List<Duration> durations) {
    final total = durations.fold<int>(0, (sum, d) => sum + d.inSeconds);
    final mins = total ~/ 60;
    if (mins < 60) return '$mins мин';
    final hours = mins ~/ 60;
    final rem = mins % 60;
    return '$hours ч $rem мин';
  }

  static String compactPlays(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }
}
