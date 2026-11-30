import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/music_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/cover_art.dart';
import '../../widgets/equalizer_sheet.dart';
import 'queue_sheet.dart';

class FullPlayerScreen extends StatefulWidget {
  const FullPlayerScreen({super.key});

  @override
  State<FullPlayerScreen> createState() => _FullPlayerScreenState();
}

class _FullPlayerScreenState extends State<FullPlayerScreen> {
  bool _showLyrics = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.player, app.library]),
      builder: (context, _) {
        final track = app.player.currentTrack;
        if (track == null) {
          return const Scaffold(
            body: Center(child: Text('Нет активного трека')),
          );
        }

        final liked = app.library.isLiked(track.id);
        final downloaded = app.library.isDownloaded(track.id);
        final activeLyricIdx = app.player.activeLyricIndex;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  track.accentColor.withValues(alpha: 0.34),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    // Top Bar
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'СЕЙЧАС ИГРАЕТ',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                track.albumTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Эквалайзер и таймер сна',
                          icon: const Icon(Icons.equalizer_rounded),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (_) => const EqualizerSheet(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Center: Cover Art OR Synced Lyrics Timeline
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: _showLyrics
                            ? Container(
                                key: const ValueKey('lyrics'),
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLow
                                      .withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                child: ListView.separated(
                                  itemCount: track.lyrics.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, i) {
                                    final line = track.lyrics[i];
                                    final isActive = i == activeLyricIdx;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          app.player.seek(line.timestamp),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                          horizontal: 6,
                                        ),
                                        child: Text(
                                          line.text,
                                          style: TextStyle(
                                            fontSize: isActive ? 20 : 16,
                                            fontWeight: isActive
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                            color: isActive
                                                ? cs.primary
                                                : cs.onSurfaceVariant
                                                    .withValues(alpha: 0.75),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Center(
                                key: const ValueKey('cover'),
                                child: CoverArt(
                                  accentColor: track.accentColor,
                                  secondaryColor: track.secondaryColor,
                                  pattern: track.pattern,
                                  size: 270,
                                  borderRadius: 30,
                                  isPlaying: app.player.isPlaying,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Track Meta + Like + Offline
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${track.artist} · ${track.bpm} BPM · ${track.mood.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: downloaded
                              ? 'В офлайн-кэше'
                              : 'Скачать в офлайн',
                          icon: Icon(
                            downloaded
                                ? Icons.offline_pin_rounded
                                : Icons.download_for_offline_outlined,
                            color: downloaded ? cs.primary : cs.onSurfaceVariant,
                          ),
                          onPressed: () => app.library.toggleDownload(track.id),
                        ),
                        IconButton(
                          icon: Icon(
                            liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: liked ? cs.primary : cs.onSurfaceVariant,
                            size: 26,
                          ),
                          onPressed: () => app.library.toggleLike(track.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Progress Slider
                    Slider(
                      value: app.player.progress,
                      onChanged: (v) {
                        final targetMs =
                            (app.player.duration.inMilliseconds * v).round();
                        app.player.seek(Duration(milliseconds: targetMs));
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          MusicFormatters.duration(app.player.position),
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          MusicFormatters.duration(app.player.duration),
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Playback Controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.shuffle_rounded,
                            color: app.player.isShuffle
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          onPressed: app.player.toggleShuffle,
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_previous_rounded, size: 36),
                          onPressed: app.player.previous,
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(18),
                          ),
                          onPressed: app.player.togglePlayPause,
                          child: Icon(
                            app.player.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 34,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next_rounded, size: 36),
                          onPressed: app.player.next,
                        ),
                        IconButton(
                          icon: Icon(
                            app.player.repeatMode == RepeatMode.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            color: app.player.repeatMode == RepeatMode.off
                                ? cs.onSurfaceVariant
                                : cs.primary,
                          ),
                          onPressed: app.player.cycleRepeatMode,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Bottom Action Bar: Lyrics & Queue
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _showLyrics = !_showLyrics),
                          icon: Icon(
                            _showLyrics
                                ? Icons.album_rounded
                                : Icons.lyrics_outlined,
                          ),
                          label: Text(_showLyrics ? 'Обложка' : 'Текст песни'),
                        ),
                        TextButton.icon(
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            constraints: BoxConstraints(
                              maxHeight: MediaQuery.of(context).size.height * 0.72,
                            ),
                            builder: (_) => const QueueSheet(),
                          ),
                          icon: const Icon(Icons.queue_music_rounded),
                          label: const Text('Очередь'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
