import 'package:flutter/material.dart';
import '../../../domain/models/music_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/cover_art.dart';
import '../../widgets/track_tile.dart';
import '../details/collection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _startMoodMix(BuildContext context, TrackMood mood) {
    final app = AppScope.of(context);
    final tracks = app.library.tracksByMood(mood);
    if (tracks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нет доступных треков для этого вайба')),
      );
      return;
    }
    app.player.playTrack(tracks.first, contextQueue: tracks);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Запущен Vibe Mix: ${mood.label} (${mood.bpmRange})'),
      ),
    );
  }

  void _showAppearanceSheet(BuildContext context) {
    final themeCtrl = AppScope.of(context).theme;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: themeCtrl,
        builder: (ctx, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Атмосфера Sonora',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Авто'),
                      icon: Icon(Icons.brightness_auto_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Светлая'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Тёмная'),
                      icon: Icon(Icons.dark_mode_rounded),
                    ),
                  ],
                  selected: {themeCtrl.themeMode},
                  onSelectionChanged: (v) => themeCtrl.setThemeMode(v.first),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Адаптация под обложку'),
                  subtitle: const Text(
                    'Палитра Material 3 меняется под текущий трек',
                  ),
                  value: themeCtrl.adaptToCoverArt,
                  onChanged: themeCtrl.setAdaptToCoverArt,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.library, app.player]),
      builder: (context, _) {
        final tracks = app.library.allTracks;
        final albums = app.library.albums;
        final playlists = app.library.playlists;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.graphic_eq_rounded, size: 26),
                SizedBox(width: 8),
                Text('Sonora'),
              ],
            ),
            actions: [
              if (app.library.offlineModeOnly)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Chip(
                    avatar: const Icon(Icons.offline_bolt_rounded, size: 15),
                    label: const Text('Офлайн', style: TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              IconButton(
                tooltip: 'Оформление',
                icon: const Icon(Icons.palette_outlined),
                onPressed: () => _showAppearanceSheet(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Vibe Mixer section
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    Text(
                      'Vibe Mixer · По настроению',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 108,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: TrackMood.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final mood = TrackMood.values[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _startMoodMix(context, mood),
                      child: Container(
                        width: 156,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              mood.color.withValues(alpha: 0.85),
                              mood.color.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(mood.icon, color: Colors.white, size: 24),
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mood.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                                Text(
                                  mood.bpmRange,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Playlists
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                child: Text(
                  'Подборки и совместные плейлисты',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              SizedBox(
                height: 192,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: playlists.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final pl = playlists[index];
                    return SizedBox(
                      width: 142,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CollectionScreen.playlist(pl),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CoverArt(
                              accentColor: pl.accentColor,
                              secondaryColor: pl.secondaryColor,
                              pattern: pl.pattern,
                              size: 138,
                              borderRadius: 18,
                              icon: pl.isCollaborative
                                  ? Icons.groups_rounded
                                  : Icons.queue_music_rounded,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pl.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              pl.isCollaborative
                                  ? 'Совместный · ${pl.trackIds.length} треков'
                                  : '${pl.trackIds.length} треков',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Albums
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Text(
                  'Релизы и альбомы',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              SizedBox(
                height: 188,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: albums.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final album = albums[index];
                    return SizedBox(
                      width: 138,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CollectionScreen.album(album),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CoverArt(
                              accentColor: album.accentColor,
                              secondaryColor: album.secondaryColor,
                              pattern: album.pattern,
                              size: 134,
                              borderRadius: 18,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              album.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${album.artist} · ${album.year}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Popular Tracks
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                child: Text(
                  'Сейчас в эфире',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              ...tracks.map(
                (t) => TrackTile(
                  track: t,
                  showBpm: true,
                  onTap: () => app.player.playTrack(t, contextQueue: tracks),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
