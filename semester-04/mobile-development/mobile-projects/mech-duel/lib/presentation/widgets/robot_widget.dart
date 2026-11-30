import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/constants/game_assets.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/game_entities.dart';

class RobotWidget extends StatelessWidget {
  const RobotWidget({super.key, required this.robot, required this.size});

  final RobotEntity robot;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool isPlayer = robot.team == Team.player;
    final Color auraColor = isPlayer ? AppTheme.playerBlue : AppTheme.enemyRed;
    final double tiltAngle = (robot.velocityY * 0.14).clamp(-0.22, 0.22);

    Widget lottieChild = RepaintBoundary(
      child: Lottie.asset(
        isPlayer ? GameAssets.playerRobotLottie : GameAssets.enemyRobotLottie,
        width: size,
        height: size,
        fit: BoxFit.contain,
        frameRate: FrameRate.max,
      ),
    );

    // Style the player robot into neon Blue Mech
    if (isPlayer) {
      lottieChild = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFF00B8FF),
          BlendMode.modulate,
        ),
        child: lottieChild,
      );
    }

    // White hit flash overlay
    if (robot.hitFlashTimer > 0) {
      lottieChild = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Colors.white.withValues(alpha: 0.75),
          BlendMode.srcATop,
        ),
        child: lottieChild,
      );
    }

    return Transform.rotate(
      angle: isPlayer ? tiltAngle : -tiltAngle,
      child: SizedBox(
        width: size * 1.25,
        height: size * 1.25,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Engine reactor glow
            Container(
              width: size * 0.65,
              height: size * 0.65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: auraColor.withValues(alpha: 0.35),
                    blurRadius: 28,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),

            // Flip enemy horizontally if needed so robots face each other
            Transform.flip(flipX: !isPlayer, child: lottieChild),

            // Energy Shield / Parry dome
            if (robot.isShieldActive)
              Container(
                width: size * 1.15,
                height: size * 1.15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: robot.isParryActive
                        ? AppTheme.energyGold
                        : auraColor,
                    width: robot.isParryActive ? 4.0 : 2.5,
                  ),
                  color: (robot.isParryActive ? AppTheme.energyGold : auraColor)
                      .withValues(alpha: 0.18),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (robot.isParryActive
                                  ? AppTheme.energyGold
                                  : auraColor)
                              .withValues(alpha: 0.5),
                      blurRadius: 16,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
