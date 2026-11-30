import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/constants/game_assets.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../services/audio_service.dart';
import 'battle_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  Difficulty _selectedDifficulty = Difficulty.veteran;

  @override
  void initState() {
    super.initState();
    AudioService.instance.startBgm();
  }

  void _startBattle() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BattleScreen(difficulty: _selectedDifficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            GameAssets.spaceBackground,
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: 0.55),
            colorBlendMode: BlendMode.darken,
          ),

          // Decorative robots on sides
          Positioned(
            left: -20,
            bottom: 0,
            top: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.85,
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF00B8FF),
                    BlendMode.modulate,
                  ),
                  child: Lottie.asset(
                    GameAssets.playerRobotLottie,
                    width: 210,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -20,
            bottom: 0,
            top: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.85,
                child: Transform.flip(
                  flipX: true,
                  child: Lottie.asset(
                    GameAssets.enemyRobotLottie,
                    width: 210,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),

          // Main Menu Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          AppTheme.playerBlue,
                          Colors.white,
                          AppTheme.enemyRed,
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'MECH DUEL',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Text(
                      'ORBITAL ARENA',
                      style: TextStyle(
                        fontSize: 13,
                        letterSpacing: 6,
                        color: Colors.white60,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Difficulty Selector
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: Difficulty.values.map((diff) {
                        final selected = diff == _selectedDifficulty;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () =>
                                setState(() => _selectedDifficulty = diff),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppTheme.playerBlue.withValues(
                                        alpha: 0.22,
                                      )
                                    : AppTheme.surfaceGlass,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.playerBlue
                                      : Colors.white24,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    diff.label,
                                    style: TextStyle(
                                      color: selected
                                          ? AppTheme.playerBlue
                                          : Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${diff.enemyMaxHp.toInt()} HP',
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 10),
                    Text(
                      _selectedDifficulty.subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Start Button
                    ElevatedButton.icon(
                      onPressed: _startBattle,
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: const Text(
                        'В БОЙ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.playerBlue,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 42,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 12,
                        shadowColor: AppTheme.playerBlue.withValues(alpha: 0.6),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Левая часть экрана — движение  •  Справа — Огонь / Щит (Парирование) / Ульта',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
