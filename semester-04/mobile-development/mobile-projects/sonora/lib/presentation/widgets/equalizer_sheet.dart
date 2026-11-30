import 'package:flutter/material.dart';
import '../../data/music_repository.dart';
import '../../state/app_scope.dart';

class EqualizerSheet extends StatelessWidget {
  const EqualizerSheet({super.key});

  static const _bandLabels = ['60Hz', '230Hz', '910Hz', '3.6k', '14k'];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: app.player,
      builder: (context, _) {
        final bands = app.player.eqBands;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.equalizer_rounded, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Звук и Эквалайзер',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Presets
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MusicRepository.eqPresets.map((preset) {
                    final selected = app.player.activeEqPresetId == preset.id;
                    return ChoiceChip(
                      label: Text(preset.name),
                      selected: selected,
                      onSelected: (_) => app.player.applyEqPreset(preset),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 5-band vertical sliders
                SizedBox(
                  height: 165,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(bands.length, (i) {
                      return Column(
                        children: [
                          Text(
                            '${(bands[i] * 12).round()} dB',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: Slider(
                                value: bands[i],
                                min: -1.0,
                                max: 1.0,
                                onChanged: (v) => app.player.setEqBand(i, v),
                              ),
                            ),
                          ),
                          Text(
                            _bandLabels[i],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const Divider(height: 28),

                // Playback speed
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Скорость воспроизведения',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SegmentedButton<double>(
                      segments: const [
                        ButtonSegment(value: 0.75, label: Text('0.75x')),
                        ButtonSegment(value: 1.0, label: Text('1x')),
                        ButtonSegment(value: 1.25, label: Text('1.25x')),
                        ButtonSegment(value: 1.5, label: Text('1.5x')),
                      ],
                      selected: {app.player.playbackSpeed},
                      onSelectionChanged: (v) =>
                          app.player.setPlaybackSpeed(v.first),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Sleep timer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Таймер сна',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final mins in [0, 15, 30, 60])
                          ChoiceChip(
                            label: Text(mins == 0 ? 'Выкл' : '$minsм'),
                            selected: mins == 0
                                ? app.player.sleepTimerRemaining == null
                                : (app.player.sleepTimerRemaining?.inMinutes ?? -1) >
                                        mins - 15 &&
                                    (app.player.sleepTimerRemaining?.inMinutes ?? -1) <=
                                        mins,
                            onSelected: (_) => app.player.setSleepTimer(
                              mins == 0 ? null : Duration(minutes: mins),
                            ),
                          ),
                      ],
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
