enum GameStatus { playing, paused, playerWon, enemyWon }

class MatchStats {
  int shotsFired = 0;
  int shotsHit = 0;
  int parries = 0;
  int maxCombo = 0;
  int currentCombo = 0;
  double elapsedSeconds = 0.0;

  double get accuracy =>
      shotsFired == 0 ? 0.0 : (shotsHit / shotsFired * 100).clamp(0.0, 100.0);

  void reset() {
    shotsFired = 0;
    shotsHit = 0;
    parries = 0;
    maxCombo = 0;
    currentCombo = 0;
    elapsedSeconds = 0.0;
  }
}
