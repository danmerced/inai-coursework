class GameConfig {
  GameConfig._();

  // Normalized arena coordinates: X in [0.0, 1.0], Y in [0.0, 1.0]
  static const double playerX = 0.14;
  static const double enemyX = 0.86;
  static const double minY = 0.16;
  static const double maxY = 0.84;

  // Robot stats
  static const double maxHp = 100.0;
  static const double maxEnergy = 100.0;
  static const double energyRegenPerSec = 22.0;

  // Combat costs & cooldowns
  static const double blasterEnergyCost = 14.0;
  static const double blasterCooldown = 0.24;
  static const double blasterDamage = 10.0;
  static const double blasterSpeed = 1.15; // screen widths per second

  static const double shieldEnergyCost = 28.0;
  static const double shieldDuration = 0.65;
  static const double shieldCooldown = 1.4;
  static const double parryWindow = 0.22; // first 220ms reflects projectile

  static const double ultimateDamage = 28.0;
  static const double ultimateSpeed = 1.6;
  static const double ultimateChargePerHit = 20.0;
  static const double ultimateChargePerParry = 35.0;

  // Hitboxes (in normalized screen units)
  static const double robotHitRadiusX = 0.065;
  static const double robotHitRadiusY = 0.11;
  static const double powerUpRadius = 0.045;

  // Power-ups
  static const double powerUpSpawnInterval = 9.0;
}
