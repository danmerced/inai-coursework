import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/game_entities.dart';
import '../../game/game_engine.dart';
import '../../services/audio_service.dart';

class HudOverlay extends StatefulWidget {
  const HudOverlay({super.key, required this.engine, required this.onPause});

  final GameEngine engine;
  final VoidCallback onPause;

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.engine,
      builder: (context, _) {
        final player = widget.engine.player;
        final enemy = widget.engine.enemy;
        final combo = widget.engine.stats.currentCombo;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Player HUD (Blue)
                    Expanded(
                      child: _RobotStatusBar(
                        name: 'BLUE MECH',
                        robot: player,
                        primaryColor: AppTheme.playerBlue,
                        alignRight: false,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Center controls & Combo
                    Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _IconHudButton(
                              icon: AudioService.instance.isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              onTap: () async {
                                await AudioService.instance.toggleMute();
                                if (mounted) setState(() {});
                              },
                            ),
                            const SizedBox(width: 8),
                            _IconHudButton(
                              icon: Icons.pause_rounded,
                              onTap: widget.onPause,
                            ),
                          ],
                        ),
                        if (combo >= 2)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.energyGold.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.energyGold,
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                '${combo}x COMBO',
                                style: const TextStyle(
                                  color: AppTheme.energyGold,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(width: 12),

                    // Enemy HUD (Red)
                    Expanded(
                      child: _RobotStatusBar(
                        name: 'RED ${widget.engine.difficulty.label}',
                        robot: enemy,
                        primaryColor: AppTheme.enemyRed,
                        alignRight: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RobotStatusBar extends StatelessWidget {
  const _RobotStatusBar({
    required this.name,
    required this.robot,
    required this.primaryColor,
    required this.alignRight,
  });

  final String name;
  final RobotEntity robot;
  final Color primaryColor;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: alignRight
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!alignRight) ...[
              Text(
                name,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              '${robot.hp.ceil()}/${robot.maxHp.toInt()}',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (alignRight) ...[
              const SizedBox(width: 8),
              Text(
                name,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),

        // HP Bar
        _NeonProgressBar(
          ratio: robot.hpRatio,
          color: robot.hpRatio < 0.3 ? Colors.orangeAccent : primaryColor,
          height: 11,
          reverse: alignRight,
        ),
        const SizedBox(height: 5),

        // Energy Bar
        _NeonProgressBar(
          ratio: robot.energyRatio,
          color: Colors.cyanAccent.withValues(alpha: 0.85),
          height: 5,
          reverse: alignRight,
        ),
        const SizedBox(height: 4),

        // Ultimate Charge Bar
        _NeonProgressBar(
          ratio: robot.ultimateRatio,
          color: AppTheme.energyGold,
          height: 4,
          reverse: alignRight,
        ),
      ],
    );
  }
}

class _NeonProgressBar extends StatelessWidget {
  const _NeonProgressBar({
    required this.ratio,
    required this.color,
    required this.height,
    required this.reverse,
  });

  final double ratio;
  final Color color;
  final double height;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(height),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: Align(
        alignment: reverse ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: ratio.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(height),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconHudButton extends StatelessWidget {
  const _IconHudButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceGlass,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
