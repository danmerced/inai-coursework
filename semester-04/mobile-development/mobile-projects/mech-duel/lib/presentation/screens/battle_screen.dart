import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../services/audio_service.dart';
import '../../core/constants/game_assets.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/game_state.dart';
import '../../game/game_engine.dart';
import '../widgets/arena_painter.dart';
import '../widgets/hud_overlay.dart';
import '../widgets/robot_widget.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key, required this.difficulty});

  final Difficulty difficulty;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(difficulty: widget.difficulty);
    _ticker = createTicker(_onTick)..start();
    AudioService.instance.setBattleMode(true);
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt > 0) {
      _engine.tick(dt);
    }
  }

  @override
  void dispose() {
    AudioService.instance.setBattleMode(false);
    _ticker.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final robotSize = (height * 0.30).clamp(90.0, 150.0);

          return ListenableBuilder(
            listenable: _engine,
            builder: (context, _) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Background + Arena with Camera Shake
                  Transform.translate(
                    offset: Offset(_engine.shakeOffsetX, _engine.shakeOffsetY),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          GameAssets.spaceBackground,
                          fit: BoxFit.cover,
                          color: Colors.black.withValues(alpha: 0.48),
                          colorBlendMode: BlendMode.darken,
                        ),

                        // High-FPS CustomPainter (stars, projectiles, particles, texts)
                        CustomPaint(
                          painter: ArenaPainter(engine: _engine),
                          size: Size(width, height),
                        ),

                        // Player Robot (Blue)
                        Positioned(
                          left:
                              _engine.player.x * width - (robotSize * 1.25) / 2,
                          top:
                              _engine.player.y * height -
                              (robotSize * 1.25) / 2,
                          child: RobotWidget(
                            robot: _engine.player,
                            size: robotSize,
                          ),
                        ),

                        // Enemy Robot (Red)
                        Positioned(
                          left:
                              _engine.enemy.x * width - (robotSize * 1.25) / 2,
                          top:
                              _engine.enemy.y * height - (robotSize * 1.25) / 2,
                          child: RobotWidget(
                            robot: _engine.enemy,
                            size: robotSize,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Left-half Touch Drag Area for smooth movement
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: width * 0.52,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onPanDown: (details) {
                        _engine.setPlayerTargetY(
                          details.localPosition.dy / height,
                        );
                      },
                      onPanUpdate: (details) {
                        _engine.setPlayerTargetY(
                          details.localPosition.dy / height,
                        );
                      },
                    ),
                  ),

                  // 3. Top HUD
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: HudOverlay(
                      engine: _engine,
                      onPause: _engine.togglePause,
                    ),
                  ),

                  // 4. Right-bottom Combat Controls
                  if (_engine.status == GameStatus.playing)
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: SafeArea(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Ultimate Button
                            _ActionButton(
                              label: 'ULT',
                              icon: Icons.flash_on_rounded,
                              color: AppTheme.energyGold,
                              enabled: _engine.player.isUltimateReady,
                              size: 62,
                              onTap: _engine.playerUltimate,
                            ),
                            const SizedBox(width: 12),

                            // Shield / Parry Button
                            _ActionButton(
                              label: 'SHIELD',
                              icon: Icons.shield_rounded,
                              color: Colors.lightBlueAccent,
                              enabled:
                                  _engine.player.shieldCooldown <= 0 &&
                                  _engine.player.energy >= 28,
                              size: 66,
                              onTap: _engine.playerShield,
                            ),
                            const SizedBox(width: 12),

                            // Fire Button
                            _ActionButton(
                              label: 'FIRE',
                              icon: Icons.gps_fixed_rounded,
                              color: AppTheme.playerBlue,
                              enabled: _engine.player.energy >= 14,
                              size: 78,
                              onTap: _engine.playerFire,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 5. Pause / Victory / Defeat Overlay
                  if (_engine.status != GameStatus.playing)
                    _MatchOverlay(
                      engine: _engine,
                      onResume: _engine.togglePause,
                      onRestart: _engine.restart,
                      onExit: () => Navigator.of(context).pop(),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.size,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: enabled ? (_) => onTap() : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.22),
            border: Border.all(color: color, width: 2.5),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 14,
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: size * 0.38),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchOverlay extends StatelessWidget {
  const _MatchOverlay({
    required this.engine,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  final GameEngine engine;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final isPaused = engine.status == GameStatus.paused;
    final isWin = engine.status == GameStatus.playerWon;

    final title = isPaused
        ? 'ПАУЗА'
        : isWin
        ? 'ПОБЕДА!'
        : 'ПОРАЖЕНИЕ';
    final titleColor = isPaused
        ? Colors.white
        : isWin
        ? AppTheme.playerBlue
        : AppTheme.enemyRed;

    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF101828),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: titleColor.withValues(alpha: 0.7),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 14),
              if (!isPaused) ...[
                _StatRow(
                  'Время боя',
                  '${engine.stats.elapsedSeconds.toStringAsFixed(1)} с',
                ),
                _StatRow(
                  'Точность',
                  '${engine.stats.accuracy.toStringAsFixed(0)}%',
                ),
                _StatRow('Макс. комбо', '${engine.stats.maxCombo}x'),
                _StatRow('Парирования', '${engine.stats.parries}'),
                const SizedBox(height: 18),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(onPressed: onExit, child: const Text('МЕНЮ')),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: isPaused ? onResume : onRestart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: titleColor,
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                      isPaused ? 'ПРОДОЛЖИТЬ' : 'РЕВАНШ',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white60)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
