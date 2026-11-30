import 'dart:math';

import '../core/constants/game_config.dart';
import '../domain/models/difficulty.dart';
import '../domain/models/game_entities.dart';

class AiController {
  AiController({required this.difficulty});

  final Difficulty difficulty;
  final Random _rng = Random();

  double _decisionTimer = 0.0;
  double _strafeTargetY = 0.5;
  double _fireDelayTimer = 0.6;

  void reset() {
    _decisionTimer = 0.0;
    _strafeTargetY = 0.5;
    _fireDelayTimer = 0.6;
  }

  void update({
    required double dt,
    required RobotEntity enemy,
    required RobotEntity player,
    required List<Projectile> projectiles,
    required void Function() onFire,
    required void Function() onShield,
    required void Function() onUltimate,
  }) {
    final bool isEnraged = enemy.hpRatio < 0.35;
    final double rageMultiplier = isEnraged ? 1.35 : 1.0;

    // 1. Check incoming threats (projectiles flying toward enemy)
    Projectile? nearestThreat;
    double nearestDist = double.infinity;

    for (final p in projectiles) {
      if (p.owner == Team.player && p.vx > 0 && !p.isExpired) {
        final dx = enemy.x - p.x;
        if (dx > 0 && dx < 0.42) {
          final dy = (p.y - enemy.y).abs();
          if (dy < GameConfig.robotHitRadiusY * 1.4 && dx < nearestDist) {
            nearestDist = dx;
            nearestThreat = p;
          }
        }
      }
    }

    // 2. React to threat: shield or dodge
    if (nearestThreat != null) {
      if (nearestDist < 0.16 &&
          enemy.shieldCooldown <= 0 &&
          enemy.energy >= GameConfig.shieldEnergyCost &&
          _rng.nextDouble() < difficulty.shieldChance * dt * 8) {
        onShield();
      } else if (_rng.nextDouble() < difficulty.dodgeChance) {
        // Dodge away from projectile Y
        final dodgeDir = (enemy.y >= nearestThreat.y) ? 1.0 : -1.0;
        double candidateY = enemy.y + dodgeDir * 0.24;
        if (candidateY < GameConfig.minY || candidateY > GameConfig.maxY) {
          candidateY = enemy.y - dodgeDir * 0.24;
        }
        _strafeTargetY = candidateY.clamp(GameConfig.minY, GameConfig.maxY);
      }
    } else {
      // 3. Periodic tactical repositioning
      _decisionTimer -= dt;
      if (_decisionTimer <= 0) {
        _decisionTimer = (0.45 + _rng.nextDouble() * 0.7) / rageMultiplier;
        // Track player loosely with slight offset
        final offset = (_rng.nextDouble() - 0.5) * 0.35;
        _strafeTargetY = (player.y + offset).clamp(
          GameConfig.minY,
          GameConfig.maxY,
        );
      }
    }

    enemy.targetY = _strafeTargetY;

    // 4. Fire or Ultimate
    if (enemy.isUltimateReady && (enemy.y - player.y).abs() < 0.18) {
      onUltimate();
      return;
    }

    _fireDelayTimer -= dt * difficulty.fireRateMultiplier * rageMultiplier;
    if (_fireDelayTimer <= 0 && enemy.fireCooldown <= 0) {
      final aimAligned = (enemy.y - player.y).abs() < 0.22;
      if (aimAligned || _rng.nextDouble() < 0.35) {
        onFire();
        _fireDelayTimer = 0.35 + _rng.nextDouble() * 0.55;
      } else {
        _fireDelayTimer = 0.15;
      }
    }
  }
}
