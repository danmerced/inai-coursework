import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/music_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/cover_art.dart';
import '../../widgets/track_tile.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen._({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.secondaryColor,
    required this.pattern,
    required this.trackIds,
    this.badge,
  });

  factory CollectionScreen.album(Album album) => CollectionScreen._(
        title: album.title,
        subtitle: '${album.artist} · ${album.year} · ${album.genre}',
        accentColor: album.accentColor,
        secondaryColor: album.secondaryColor,
        pattern: album.pattern,
        trackIds: album.trackIds,
        badge: 'АЛЬБОМ',
      );

  factory CollectionScreen.playlist(Playlist playlist) => CollectionScreen._(
        title: playlist.title,
        subtitle: playlist.description,
        accentColor: playlist.accentColor,
        secondaryColor: playlist.secondaryColor,
        pattern: playlist.pattern,
        trackIds: playlist.trackIds,
        badge: playlist.isCollaborative ? 'СОВМЕСТНЫЙ ПЛЕЙЛИСТ' : 'ПЛЕЙЛИСТ',
      );

  final String title;
  final String subtitle;
  final Color accentColor;
  final Color secondaryColor;
  final CoverPattern pattern;
  final List<String> trackIds;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tracks = app.library.getTracksByIds(trackIds);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              children: [
                CoverArt(
                  accentColor: accentColor,
                  secondaryColor: secondaryColor,
                  pattern: pattern,
                  size: 196,
                  borderRadius: 26,
                ),
                const SizedBox(height: 16),
                if (badge != null)
                  Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: cs.primary,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  '${tracks.length} треков · ${MusicFormatters.totalDuration(tracks.map((t) => t.duration).toList())}',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: tracks.isEmpty
                          ? null
                          : () => app.player.playTrack(
                                tracks.first,
                                contextQueue: tracks,
                              ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Слушать'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.tonalIcon(
                      onPressed: tracks.isEmpty
                          ? null
                          : () {
                              final shuffled = List<Track>.from(tracks)..shuffle();
                              app.player.playTrack(
                                shuffled.first,
                                contextQueue: shuffled,
                              );
                            },
                      icon: const Icon(Icons.shuffle_rounded),
                      label: const Text('Перемешать'),
                    ),
                  ],
                ),
              ],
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
  }
}
