import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/game_config.dart';
import '../core/theme/app_theme.dart';
import '../domain/models/difficulty.dart';
import '../domain/models/game_entities.dart';
import '../domain/models/game_state.dart';
import '../services/audio_service.dart';
import 'ai_controller.dart';

class StarPoint {
  StarPoint({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.alpha,
  });

  double x;
  double y;
  final double speed;
  final double size;
  final double alpha;
}

class GameEngine extends ChangeNotifier {
  GameEngine({required this.difficulty})
    : _ai = AiController(difficulty: difficulty),
      player = RobotEntity(
        team: Team.player,
        x: GameConfig.playerX,
        y: 0.5,
        maxHp: GameConfig.maxHp,
        maxEnergy: GameConfig.maxEnergy,
      ),
      enemy = RobotEntity(
        team: Team.enemy,
        x: GameConfig.enemyX,
        y: 0.5,
        maxHp: difficulty.enemyMaxHp,
        maxEnergy: GameConfig.maxEnergy,
      ) {
    _initStars();
  }

  final Difficulty difficulty;
  final AiController _ai;
  final Random _rng = Random();

  final RobotEntity player;
  final RobotEntity enemy;
  final MatchStats stats = MatchStats();

  final List<Projectile> projectiles = [];
  final List<Particle> particles = [];
  final List<PowerUpOrb> powerUps = [];
  final List<FloatingText> floatingTexts = [];
  final List<StarPoint> stars = [];

  GameStatus status = GameStatus.playing;

  // Camera shake & parallax
  double shakeIntensity = 0.0;
  double shakeOffsetX = 0.0;
  double shakeOffsetY = 0.0;
  double bgScrollOffset = 0.0;

  int _nextEntityId = 1;
  double _powerUpSpawnTimer = 5.0;

  void _initStars() {
    stars.clear();
    for (int i = 0; i < 45; i++) {
      stars.add(
        StarPoint(
          x: _rng.nextDouble(),
          y: _rng.nextDouble(),
          speed: 0.02 + _rng.nextDouble() * 0.08,
          size: 1.0 + _rng.nextDouble() * 2.2,
          alpha: 0.25 + _rng.nextDouble() * 0.65,
        ),
      );
    }
  }

  void restart() {
    player
      ..y = 0.5
      ..targetY = 0.5
      ..velocityY = 0.0
      ..hp = player.maxHp
      ..energy = player.maxEnergy
      ..ultimateCharge = 0.0
      ..fireCooldown = 0.0
      ..shieldTimer = 0.0
      ..shieldCooldown = 0.0
      ..hitFlashTimer = 0.0
      ..tripleShotTimer = 0.0;

    enemy
      ..y = 0.5
      ..targetY = 0.5
      ..velocityY = 0.0
      ..hp = enemy.maxHp
      ..energy = enemy.maxEnergy
      ..ultimateCharge = 0.0
      ..fireCooldown = 0.0
      ..shieldTimer = 0.0
      ..shieldCooldown = 0.0
      ..hitFlashTimer = 0.0
      ..tripleShotTimer = 0.0;

    projectiles.clear();
    particles.clear();
    powerUps.clear();
    floatingTexts.clear();
    stats.reset();
    _ai.reset();
    _powerUpSpawnTimer = 5.0;
    shakeIntensity = 0.0;
    status = GameStatus.playing;
    notifyListeners();
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
    }
    notifyListeners();
  }

  void setPlayerTargetY(double normalizedY) {
    if (status != GameStatus.playing) return;
    player.targetY = normalizedY.clamp(GameConfig.minY, GameConfig.maxY);
  }

  void playerFire() {
    if (status != GameStatus.playing) return;
    _fireBlaster(player);
  }

  void playerShield() {
    if (status != GameStatus.playing) return;
    _activateShield(player);
  }

  void playerUltimate() {
    if (status != GameStatus.playing) return;
    _fireUltimate(player);
  }

  void tick(double dt) {
    // Clamp dt to avoid physics jumps after frame drops
    final safeDt = dt.clamp(0.0, 0.05);

    // Always animate background stars gently
    bgScrollOffset = (bgScrollOffset + safeDt * 0.015) % 1.0;
    for (final star in stars) {
      star.x -= star.speed * safeDt;
      if (star.x < 0) {
        star.x = 1.0;
        star.y = _rng.nextDouble();
      }
    }

    if (status != GameStatus.playing) {
      notifyListeners();
      return;
    }

    stats.elapsedSeconds += safeDt;

    _updateRobot(player, safeDt, moveSpeed: 7.5);
    _updateRobot(enemy, safeDt, moveSpeed: difficulty.reactionSpeed);

    _ai.update(
      dt: safeDt,
      enemy: enemy,
      player: player,
      projectiles: projectiles,
      onFire: () => _fireBlaster(enemy),
      onShield: () => _activateShield(enemy),
      onUltimate: () => _fireUltimate(enemy),
    );

    _updatePowerUps(safeDt);
    _updateProjectiles(safeDt);
    _updateParticles(safeDt);
    _updateFloatingTexts(safeDt);
    _updateCameraShake(safeDt);

    notifyListeners();
  }

  void _updateRobot(RobotEntity r, double dt, {required double moveSpeed}) {
    final prevY = r.y;
    r.y += (r.targetY - r.y) * (moveSpeed * dt).clamp(0.0, 1.0);
    r.y = r.y.clamp(GameConfig.minY, GameConfig.maxY);
    r.velocityY = (r.y - prevY) / (dt > 0 ? dt : 0.016);

    r.energy = (r.energy + GameConfig.energyRegenPerSec * dt).clamp(
      0.0,
      r.maxEnergy,
    );

    if (r.fireCooldown > 0) r.fireCooldown = max(0.0, r.fireCooldown - dt);
    if (r.shieldCooldown > 0) {
      r.shieldCooldown = max(0.0, r.shieldCooldown - dt);
    }
    if (r.hitFlashTimer > 0) r.hitFlashTimer = max(0.0, r.hitFlashTimer - dt);
    if (r.tripleShotTimer > 0) {
      r.tripleShotTimer = max(0.0, r.tripleShotTimer - dt);
    }

    if (r.shieldTimer > 0) {
      r.shieldTimer = max(0.0, r.shieldTimer - dt);
      r.shieldActiveElapsed += dt;
    } else {
      r.shieldActiveElapsed = 0.0;
    }
  }

  void _fireBlaster(RobotEntity shooter) {
    if (shooter.fireCooldown > 0 ||
        shooter.energy < GameConfig.blasterEnergyCost) {
      return;
    }

    shooter.energy -= GameConfig.blasterEnergyCost;
    shooter.fireCooldown = GameConfig.blasterCooldown;

    final bool isPlayer = shooter.team == Team.player;
    final double dir = isPlayer ? 1.0 : -1.0;
    final Color color = isPlayer ? AppTheme.playerBlue : AppTheme.enemyRed;
    final double spawnX = shooter.x + dir * 0.055;

    final List<double> spreadVy = shooter.tripleShotTimer > 0
        ? [-0.22, 0.0, 0.22]
        : [0.0];

    for (final vy in spreadVy) {
      projectiles.add(
        Projectile(
          id: _nextEntityId++,
          owner: shooter.team,
          type: ProjectileType.normal,
          x: spawnX,
          y: shooter.y,
          vx: dir * GameConfig.blasterSpeed,
          vy: vy,
          damage: GameConfig.blasterDamage,
          color: color,
        ),
      );
    }

    if (isPlayer) stats.shotsFired++;
    AudioService.instance.playLaser(volume: isPlayer ? 0.45 : 0.28);
  }

  void _activateShield(RobotEntity robot) {
    if (robot.shieldCooldown > 0 ||
        robot.energy < GameConfig.shieldEnergyCost) {
      return;
    }
    robot.energy -= GameConfig.shieldEnergyCost;
    robot.shieldTimer = GameConfig.shieldDuration;
    robot.shieldCooldown = GameConfig.shieldCooldown;
    robot.shieldActiveElapsed = 0.0;
  }

  void _fireUltimate(RobotEntity shooter) {
    if (!shooter.isUltimateReady) return;
    shooter.ultimateCharge = 0.0;
    shooter.fireCooldown = 0.35;

    final bool isPlayer = shooter.team == Team.player;
    final double dir = isPlayer ? 1.0 : -1.0;

    projectiles.add(
      Projectile(
        id: _nextEntityId++,
        owner: shooter.team,
        type: ProjectileType.ultimate,
        x: shooter.x + dir * 0.06,
        y: shooter.y,
        vx: dir * GameConfig.ultimateSpeed,
        vy: 0.0,
        damage: GameConfig.ultimateDamage,
        color: isPlayer ? AppTheme.energyGold : const Color(0xFFFF6D00),
        radius: 16.0,
      ),
    );

    _triggerShake(8.0);
    AudioService.instance.playExplosion(volume: 0.55);
    _spawnBurst(
      x: shooter.x + dir * 0.05,
      y: shooter.y,
      color: AppTheme.energyGold,
      count: 14,
    );
  }

  void _updatePowerUps(double dt) {
    _powerUpSpawnTimer -= dt;
    if (_powerUpSpawnTimer <= 0 && powerUps.length < 2) {
      _powerUpSpawnTimer = GameConfig.powerUpSpawnInterval;
      final types = PowerUpType.values;
      final chosen = types[_rng.nextInt(types.length)];
      powerUps.add(
        PowerUpOrb(
          id: _nextEntityId++,
          type: chosen,
          x: 0.42 + _rng.nextDouble() * 0.16,
          y: 0.12,
          vy: 0.11,
        ),
      );
    }

    for (final orb in powerUps) {
      orb.y += orb.vy * dt;
      orb.pulsePhase += dt * 4.5;
      if (orb.y > 0.92) orb.isCollected = true;
    }
    powerUps.removeWhere((o) => o.isCollected);
  }

  void _updateProjectiles(double dt) {
    for (final p in projectiles) {
      if (p.isExpired) continue;

      p.x += p.vx * dt;
      p.y += p.vy * dt;

      // Bounce off top/bottom arena bounds
      if (p.y < 0.08 || p.y > 0.92) {
        p.vy = -p.vy;
        p.y = p.y.clamp(0.08, 0.92);
      }

      if (p.x < -0.05 || p.x > 1.05) {
        p.isExpired = true;
        if (p.owner == Team.player) stats.currentCombo = 0;
        continue;
      }

      // Check collision with power-up orbs
      for (final orb in powerUps) {
        if (orb.isCollected) continue;
        final dx = (p.x - orb.x).abs();
        final dy = (p.y - orb.y).abs();
        if (dx < GameConfig.powerUpRadius &&
            dy < GameConfig.powerUpRadius * 1.4) {
          orb.isCollected = true;
          p.isExpired = true;
          final beneficiary = p.owner == Team.player ? player : enemy;
          _applyPowerUp(beneficiary, orb);
          break;
        }
      }
      if (p.isExpired) continue;

      // Check collision with target robot
      final target = p.owner == Team.player ? enemy : player;
      final hitX = (p.x - target.x).abs() < GameConfig.robotHitRadiusX;
      final hitY = (p.y - target.y).abs() < GameConfig.robotHitRadiusY;

      if (hitX && hitY) {
        _handleRobotHit(target, p);
      }
    }

    projectiles.removeWhere((p) => p.isExpired);
  }

  void _applyPowerUp(RobotEntity robot, PowerUpOrb orb) {
    Color color;
    String label;
    switch (orb.type) {
      case PowerUpType.heal:
        robot.hp = (robot.hp + 20).clamp(0.0, robot.maxHp);
        color = AppTheme.healGreen;
        label = '+20 HP';
        break;
      case PowerUpType.energyBoost:
        robot.energy = robot.maxEnergy;
        robot.ultimateCharge = (robot.ultimateCharge + 30).clamp(0.0, 100.0);
        color = AppTheme.energyGold;
        label = 'MAX ENERGY!';
        break;
      case PowerUpType.tripleShot:
        robot.tripleShotTimer = 6.0;
        color = AppTheme.playerBlue;
        label = 'TRIPLE SHOT!';
        break;
    }

    _spawnBurst(x: orb.x, y: orb.y, color: color, count: 16);
    floatingTexts.add(
      FloatingText(text: label, x: orb.x, y: orb.y, color: color, fontSize: 16),
    );
    AudioService.instance.playLaser(volume: 0.6);
  }

  void _handleRobotHit(RobotEntity target, Projectile p) {
    // 1. Perfect Parry!
    if (target.isParryActive && p.type != ProjectileType.ultimate) {
      p.owner = target.team;
      p.type = ProjectileType.reflected;
      p.vx = -p.vx * 1.35;
      p.damage = p.damage * 1.6;
      p.color = Colors.white;
      target.ultimateCharge =
          (target.ultimateCharge + GameConfig.ultimateChargePerParry).clamp(
            0.0,
            100.0,
          );

      if (target.team == Team.player) stats.parries++;

      _triggerShake(7.0);
      _spawnBurst(x: p.x, y: p.y, color: Colors.white, count: 18);
      floatingTexts.add(
        FloatingText(
          text: 'PARRY!',
          x: target.x,
          y: target.y - 0.1,
          color: AppTheme.energyGold,
          fontSize: 22,
        ),
      );
      AudioService.instance.playLaser(volume: 0.75);
      return;
    }

    // 2. Regular Shield Block (reduces damage by 75%)
    double finalDamage = p.damage;
    bool blocked = false;
    if (target.isShieldActive) {
      finalDamage = p.damage * 0.25;
      blocked = true;
    }

    p.isExpired = true;
    target.hp = (target.hp - finalDamage).clamp(0.0, target.maxHp);
    target.hitFlashTimer = 0.16;

    // Charge attacker's ultimate & update combo
    final attacker = target.team == Team.enemy ? player : enemy;
    attacker.ultimateCharge =
        (attacker.ultimateCharge + GameConfig.ultimateChargePerHit).clamp(
          0.0,
          100.0,
        );

    if (attacker.team == Team.player) {
      stats.shotsHit++;
      stats.currentCombo++;
      if (stats.currentCombo > stats.maxCombo) {
        stats.maxCombo = stats.currentCombo;
      }
    } else {
      stats.currentCombo = 0;
    }

    _triggerShake(p.type == ProjectileType.ultimate ? 14.0 : 5.5);
    _spawnBurst(
      x: p.x,
      y: p.y,
      color: blocked ? AppTheme.playerBlue : p.color,
      count: p.type == ProjectileType.ultimate ? 26 : 12,
    );

    floatingTexts.add(
      FloatingText(
        text: blocked
            ? 'BLOCK -${finalDamage.round()}'
            : '-${finalDamage.round()}',
        x: target.x,
        y: target.y - 0.08,
        color: blocked ? Colors.lightBlueAccent : Colors.white,
        fontSize: p.type == ProjectileType.ultimate ? 24 : 18,
      ),
    );

    AudioService.instance.playExplosion(
      volume: p.type == ProjectileType.ultimate ? 0.85 : 0.45,
    );

    // Check Victory / Defeat
    if (!target.isAlive) {
      _spawnBurst(
        x: target.x,
        y: target.y,
        color: AppTheme.energyGold,
        count: 45,
      );
      _triggerShake(18.0);
      AudioService.instance.playExplosion(volume: 1.0);
      status = target.team == Team.enemy
          ? GameStatus.playerWon
          : GameStatus.enemyWon;
    }
  }

  void _spawnBurst({
    required double x,
    required double y,
    required Color color,
    required int count,
  }) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = 0.12 + _rng.nextDouble() * 0.45;
      particles.add(
        Particle(
          x: x,
          y: y,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed,
          color: color,
          size: 2.5 + _rng.nextDouble() * 4.5,
          maxLife: 0.25 + _rng.nextDouble() * 0.35,
        ),
      );
    }
  }

  void _updateParticles(double dt) {
    for (final pt in particles) {
      pt.x += pt.vx * dt;
      pt.y += pt.vy * dt;
      pt.life -= dt;
    }
    particles.removeWhere((pt) => pt.isDead);
  }

  void _updateFloatingTexts(double dt) {
    for (final ft in floatingTexts) {
      ft.y -= 0.12 * dt;
      ft.life -= dt;
    }
    floatingTexts.removeWhere((ft) => ft.isDead);
  }

  void _triggerShake(double amount) {
    shakeIntensity = max(shakeIntensity, amount);
  }

  void _updateCameraShake(double dt) {
    if (shakeIntensity > 0.1) {
      shakeOffsetX = (_rng.nextDouble() - 0.5) * 2 * shakeIntensity;
      shakeOffsetY = (_rng.nextDouble() - 0.5) * 2 * shakeIntensity;
      shakeIntensity *= pow(0.05, dt).toDouble();
    } else {
      shakeIntensity = 0.0;
      shakeOffsetX = 0.0;
      shakeOffsetY = 0.0;
    }
  }
}
