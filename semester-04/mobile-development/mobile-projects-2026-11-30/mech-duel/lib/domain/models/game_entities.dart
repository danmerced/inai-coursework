import 'package:flutter/material.dart';

enum Team { player, enemy }

enum ProjectileType { normal, ultimate, reflected }

enum PowerUpType { heal, energyBoost, tripleShot }

class RobotEntity {
  RobotEntity({
    required this.team,
    required this.x,
    required this.y,
    required this.maxHp,
    required this.maxEnergy,
  }) : hp = maxHp,
       targetY = y,
       energy = maxEnergy;

  final Team team;
  final double x;
  double y;
  double targetY;
  double velocityY = 0.0;

  double hp;
  final double maxHp;
  double energy;
  final double maxEnergy;
  double ultimateCharge = 0.0; // 0..100

  double fireCooldown = 0.0;
  double shieldTimer = 0.0;
  double shieldCooldown = 0.0;
  double shieldActiveElapsed = 0.0;

  double hitFlashTimer = 0.0;
  double tripleShotTimer = 0.0;

  bool get isShieldActive => shieldTimer > 0;
  bool get isParryActive => isShieldActive && shieldActiveElapsed <= 0.22;
  bool get isUltimateReady => ultimateCharge >= 100.0;
  bool get isAlive => hp > 0;
  double get hpRatio => (hp / maxHp).clamp(0.0, 1.0);
  double get energyRatio => (energy / maxEnergy).clamp(0.0, 1.0);
  double get ultimateRatio => (ultimateCharge / 100.0).clamp(0.0, 1.0);
}

class Projectile {
  Projectile({
    required this.id,
    required this.owner,
    required this.type,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.damage,
    required this.color,
    this.radius = 8.0,
  });

  final int id;
  Team owner;
  ProjectileType type;
  double x;
  double y;
  double vx;
  double vy;
  double damage;
  Color color;
  final double radius;
  bool isExpired = false;
}

class Particle {
  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.maxLife,
  }) : life = maxLife;

  double x;
  double y;
  double vx;
  double vy;
  final Color color;
  final double size;
  final double maxLife;
  double life;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
  bool get isDead => life <= 0;
}

class PowerUpOrb {
  PowerUpOrb({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.vy,
  });

  final int id;
  final PowerUpType type;
  double x;
  double y;
  double vy;
  double pulsePhase = 0.0;
  bool isCollected = false;
}

class FloatingText {
  FloatingText({
    required this.text,
    required this.x,
    required this.y,
    required this.color,
    this.fontSize = 18.0,
    this.maxLife = 0.85,
  }) : life = maxLife;

  final String text;
  double x;
  double y;
  final Color color;
  final double fontSize;
  final double maxLife;
  double life;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
  bool get isDead => life <= 0;
}
